# Pase a producción — pendiente

**13/12/2026:** migraciones aplicadas en `trolley` en una sola transacción (BD vacía, 0 registros): V011–V016 (sin los `ADD COLUMN created_by_name/updated_by_name`, ya existían) y V033–V041. Verificado con la consulta del paso 3: igual que `metro`. Falta: variables en Railway, merge `dev` → `main` (backend y frontend) y verificación (paso 5). El reporte de estado (`/api/v1/status-reports`, solo ADMIN) no requiere migración.

Cambios hechos entre el 13/11/2026 y el 15/11/2026 que todavía no están en producción (`trolley.proxy.rlwy.net`).
Ya están probados a mano contra la base de pruebas (`metro`).

## 1. Qué se va a desplegar

**Backend** (commit sugerido: `add net charge, bank balance validation and split balance request dtos` + `add general balance module for admin`)
- Agentes: cargo neto, saldo bancario obligatorio (409 si no coincide), `GET /api/v1/agents/previous-balance`.
- Balance: requests separados en Create/Update, `version` en la respuesta.
- Módulo nuevo `generalbalance`: `/api/v1/general-balances`, solo ADMIN. Se genera automático (retiros de agentes, pagos R, préstamos desembolsados, devoluciones) y se recalcula con `POST /{id}/recalculate`.
- Devoluciones: `refunded_at` y `refunded_by` al marcar DEVUELTO.
- Balance del agente: solo dinero entregado es manual; cobranza, vales y devoluciones se calculan con lo que registró el agente en el día; `POST /api/v1/balances/{id}/recalculate`; caja anterior = balance de ayer del agente o 0.

**Frontend** (commit sugerido: `add net charge, bank balance check and previous balance preview to agent form` + `add general balance view for admin and keep roles claim in session`)
- Formulario de agentes con claves en inglés, `version`, saldo bancario y vista previa del saldo anterior.
- Balance: si el usuario es ADMIN usa Balance General (título y ticket "BALANCE GENERAL").
- `lib/auth0.ts`: `beforeSessionSaved` conserva el claim `https://www.creditoshorizonte.com/roles` en la sesión.

## 2. Orden

1. Revisar el estado de `trolley` (paso 3).
2. Aplicar las migraciones que falten en `trolley` (paso 4), **antes** de desplegar el backend.
3. En Railway (servicio backend → Variables) agregar `APP_RATE_LIMIT_REQUESTS_PER_MINUTE=300` (paso 7).
4. Push del backend → Railway despliega.
5. Push del frontend → Railway despliega.
6. Verificar (paso 5).

Las credenciales de `trolley` no están en `credentials.txt` (ese archivo apunta a `metro`); sacarlas de Railway.

## 3. Revisar el estado de trolley

Producción se creó desde `DDL.txt`, que estaba desactualizado, así que probablemente le faltan V011–V016. Confirmar antes de aplicar nada:

```sql
SELECT table_name, column_name, data_type
FROM information_schema.columns
WHERE table_name IN ('cash_box', 'agent_daily_records', 'balance_daily_records')
  AND column_name IN ('agent_sub', 'created_at', 'updated_at', 'created_by_name', 'updated_by_name',
                      'caja_anterior', 'previous_cash', 'bank_balance')
   OR (table_name = 'loan_refunds' AND column_name IN ('refunded_at', 'refunded_by'))
ORDER BY table_name, column_name;

SELECT conname, conrelid::regclass FROM pg_constraint
WHERE conrelid::regclass::text IN ('cash_box', 'agent_daily_records', 'balance_daily_records')
  AND contype = 'u';

SELECT table_name FROM information_schema.tables WHERE table_name LIKE 'general_balance%';

SELECT table_name, column_name FROM information_schema.columns
WHERE (table_name = 'loan_payments' AND column_name IN ('payment_method', 'credit_amount'))
   OR (table_name = 'loans' AND column_name IN ('credit_balance', 'on_hold_since',
                                              'renewed_from_loan_id', 'cash_disbursed',
                                              'reversed_at', 'reversed_by'))
ORDER BY table_name, column_name;
```

Cómo leer el resultado:

| Si en trolley… | Falta |
|---|---|
| `cash_box` no tiene `UNIQUE(created_by, date)` | V011 |
| `cash_box.created_at` es `timestamp without time zone` | V012 |
| `agent_daily_records` tiene `agent_sub` | V013 |
| `agent_daily_records.created_at` es `timestamp without time zone` | V014 |
| `balance_daily_records` tiene `caja_anterior` (columnas en español) | V015 |
| `balance_daily_records` tiene `agent_sub` | V016 |
| `agent_daily_records` no tiene `bank_balance` | V033 |
| No existen las tablas `general_balance_*` | V034 |
| `loan_refunds` no tiene `refunded_at` | V035 |
| `loan_refunds` no tiene `refunded_by` | V036 |
| No existe la tabla `notifications` | V037 |
| `loan_payments` no tiene `payment_method` | V038 |
| `loans` no tiene `credit_balance` / `on_hold_since` o `loan_payments` no tiene `credit_amount` | V039 |
| `loans` no tiene `renewed_from_loan_id` / `cash_disbursed` | V040 |
| `loans` no tiene `reversed_at` / `reversed_by` | V041 |

## 4. Aplicar migraciones

Ejecutar todo en **una sola transacción** (`psql -1 -v ON_ERROR_STOP=1 -f ...`) para que, si algo falla, no quede a medias.

- **V011 y V013:** los `ADD COLUMN created_by_name / updated_by_name` fallan si las columnas ya existen (en `metro` ya existían y se quitaron de esas líneas). Revisar con la consulta del paso 3 y quitar esas líneas si corresponde.
- **V011 y V013:** los `UNIQUE(created_by, date)` fallan si hay duplicados. Producción no tiene registros operativos, pero conviene revisarlo antes:
  ```sql
  SELECT created_by, date, count(*) FROM cash_box GROUP BY 1, 2 HAVING count(*) > 1;
  SELECT created_by, date, count(*) FROM agent_daily_records GROUP BY 1, 2 HAVING count(*) > 1;
  ```
- **V013 y V016:** al borrar `agent_sub` también se borran los índices viejos sobre esa columna.
- **V033:** `bank_balance` es nullable. Si hubiera registros de agente viejos, decidir si se les pone `bank_balance = balance` (como se hizo en `metro`).
- **V035:** agrega `loan_refunds.refunded_at` y copia `updated_at` a las devoluciones ya DEVUELTO. Desde el deploy, `RefundMarkDevueltoUseCase` lo llena al marcar DEVUELTO.
- **V036:** agrega `loan_refunds.refunded_by` y copia `updated_by` a las devoluciones ya DEVUELTO (puede no ser exacto si después se editaron observaciones).
- **V037:** crea `notifications` (descuadres de caja para el admin).
- **V034:** crea `general_balance_daily_records` (UNIQUE por fecha: se asume un solo ADMIN), `general_balance_income_lines` y `general_balance_expense_lines`.
- **V038:** agrega `loan_payments.payment_method` (`CASH`/`BANK`, NOT NULL, default `CASH`, CHECK) e índice `(paid_date, payment_method)`. Los pagos existentes quedan como `CASH`.
- **V039:** agrega `loans.credit_balance` (default 0), `loans.on_hold_since` y `loan_payments.credit_amount` (default 0). Requerida por el backend: sin ella fallan las consultas de préstamos y pagos.
- **V040:** agrega `loans.renewed_from_loan_id` (FK → loans) y `loans.cash_disbursed`; copia `amount` a `cash_disbursed` en los préstamos existentes y luego lo deja NOT NULL. Requerida por el backend: sin ella falla cualquier lectura de préstamos.
- V038, V039 y V040 se aplicaron en `metro` el 29/11/2026 sin errores. Van juntas y en orden, porque el backend de `feature/standby` usa las tres.
- **V041:** agrega `loans.reversed_at` y `loans.reversed_by`; copia `updated_at` / `updated_by` a los préstamos ya extornados (puede no ser exacto si después se editaron sus observaciones). Requerida por el backend: sin ella falla cualquier lectura de préstamos.

Orden: V011 → V012 → V013 → V014 → V015 → V016 → V033 → V034 → V035 → V036 → V037 → V038 → V039 → V040 → V041 (solo las que falten).

## 5. Verificar después del deploy

- [ ] Volver a correr la consulta del paso 3: todo debe verse como en `metro`.
- [ ] **Cerrar sesión y volver a entrar** con cada usuario. Las sesiones creadas antes de este deploy no traen el rol (la librería lo descartaba) y el admin vería "Balance" en vez de "Balance General".
- [ ] Admin: Balance dice "Balance General"; crear un registro (diálogo con fecha) y revisar que dinero entregado, cobranza, vales y devoluciones cuadren con lo del día; probar Recalcular; el ticket dice "BALANCE GENERAL".
- [ ] Agente: Balance sigue diciendo "Balance" y muestra solo sus registros.
- [ ] Agente: crear un balance (solo fecha y dinero entregado) y revisar que cobranza, vales y devoluciones sean solo los suyos del día; probar Recalcular.
- [ ] Agente: crear un registro de Agentes con saldo bancario que coincida (se guarda) y otro que no coincida (Guardar deshabilitado / 409).
- [ ] Menú lateral: el rol aparece debajo del nombre del usuario.

## 6. Después del pase

- Marcar en `DATABASE.md` que V034–V041 (y las que se apliquen) ya están en producción. Hoy dice "pendiente en producción".
- Revisar si `DDL.txt` y `DATABASE.md` siguen mostrando `agent_sub`, columnas en español o timestamps sin zona en `cash_box`, `agent_daily_records` y `balance_daily_records`, y actualizarlos.
- Rotar credenciales (pendiente desde octubre).
- Borrar este archivo o moverlo a un histórico.

## 7. Tiempo real (SSE)

- Backend: `GET /api/v1/events` (módulo `realtime`). No requiere migración.
- Verificar con dos agentes en navegadores distintos: crear un préstamo o pago en uno y que la lista del otro se actualice sola.
- Si a través de Cloudflare la lista no se actualiza al instante, revisar que no esté cacheando ni bufferizando `/api/v1/events` (debe salir `Content-Type: text/event-stream`).
- [ ] **Antes del deploy del backend**, agregar en Railway `APP_RATE_LIMIT_REQUESTS_PER_MINUTE=300`. El default es 60 por minuto por IP (`app.rate-limit.requests-per-minute`) y los agentes de la oficina comparten la misma IP; con el tiempo real cada evento hace que todas sus pestañas vuelvan a pedir datos. Después del deploy, revisar que no aparezcan 429.

## 8. Caja con cuadre y Notificaciones

- [ ] **Auth0 Action (Login flow)**: debe incluir el nombre en el access token. Si ya se hizo para pruebas, en producción es el mismo tenant y no hay que repetirlo:
  ```js
  api.accessToken.setCustomClaim(`${namespace}/name`, event.user.name);
  ```
- Requiere V037.
- [ ] Agente: sin registro de Agentes y Balance del día, Guardar en Caja está deshabilitado.
- [ ] Agente: caja que no cuadra → "La caja no coincide", no se guarda; al admin le llega la notificación al instante (contador en el menú).
- [ ] Agente: caja que cuadra → "La caja coincide" y se guarda.
- [ ] Admin: en Notificaciones ve agente (nombre), fecha, monto ingresado, esperado, diferencia y desglose; marcar leída / todas.

## 9. Proxy del backend en Next (token fuera del navegador)

- El frontend ya no llama al backend directo: todo va a `/api/backend/...` (`app/api/backend/[...path]/route.ts`), que agrega el token de Auth0 en el servidor. Ya no existe la cookie `access_token`; el middleware borra la que tengan los usuarios.
- [ ] **Antes del deploy del frontend**, en Railway (servicio frontend → Variables) agregar `BACKEND_URL` con la URL del backend. Puede ser la interna (`http://<backend>.railway.internal:<puerto>`). Si no se agrega, usa `NEXT_PUBLIC_BACKEND_URL`.
- El proxy reenvía `X-Forwarded-For`, así que el rate limit sigue siendo por IP del usuario. Después del deploy, revisar que no aparezcan 429.
- [ ] En el navegador (Network): las llamadas salen a `/api/backend/api/v1/...` y no hay cookie `access_token`.
- [ ] Tiempo real sigue funcionando a través del proxy (si no, revisar buffering de `/api/backend/api/v1/events`).
- [ ] Descargar un PDF (vale, recibo, devolución).
- [ ] Con la sesión vencida, cualquier acción manda al login y vuelve a la página.

## 10. Otros cambios del 16–17/11/2026 (sin migración)

- Backend: pagos, préstamos, facturas y devoluciones guardan `created_by_name` (claim `name` del token). Los registros antiguos muestran "—".
- Backend: pagos aceptan desde S/ 0.01 y máximo 2 decimales.
- Backend: errores de negocio (anular préstamo con pagos, descuento inválido) responden 409 con el motivo; "no encontrado" responde 404; `IllegalArgumentException` responde 400.
- Frontend: inputs numéricos reemplazados por `NumericInput` (sin flechas, sin "0123", sin cambio con la rueda).
- Frontend: Registrar caja deshabilitado sin Agentes y Balance de hoy; fechas por defecto de Caja y Agentes se recalculan al abrir el formulario.
- Frontend: "Total a pagar" de cada cuota descuenta lo ya pagado.
- Frontend: recibos y devoluciones ya no se imprimen solos; solo con el botón Imprimir.
- Frontend: respuesta 401 redirige al login.
- [ ] Registrar un pago y revisar que "Registrado por" muestre el nombre en Pagos, Kardex e Impuestos (préstamo nuevo).

## 11. Saldo a favor, stand by, renovación y reportes (29–30/11/2026)

Rama `feature/standby` (backend y frontend). Antes de producción: pasarla a `dev` y luego a `main`. Requiere V038, V039 y V040 (paso 4).

**Backend**
- Medio de pago en cada pago (`paymentMethod`: `CASH`/`BANK`, obligatorio). Balance y Balance General suman como cobranza solo `CASH`.
- Pago que no cubre la cuota: mora → interés → resto a saldo a favor; préstamo y cuotas pendientes pasan a `ON_HOLD` (stand by), interés y mora congelados a `on_hold_since`. En stand by no se reciben pagos ni descuentos.
- Lista de préstamos: filtro por defecto `OPEN` (ACTIVE + ON_HOLD).
- Liquidar: `GET /api/v1/loans/{id}/settlement`, `POST /api/v1/loans/{id}/settle`.
- Aplicar a capital: `GET/POST /api/v1/loans/{id}/apply-credit` (cierra la cuota en stand by, recalcula las restantes y agrega una al final; bloqueado si el saldo no cubre interés y mora pendientes).
- Renovar: `GET /api/v1/loans/{id}/renewal?amount=`, `POST /api/v1/loans/{id}/renew`. Préstamo anterior → `RENEWED`; el nuevo guarda `renewed_from_loan_id` y `cash_disbursed`.
- Balance y Balance General: "vales" suman `cash_disbursed` en vez de `amount`.
- Notificaciones al admin: `LOAN_SETTLED`, `LOAN_CREDIT_APPLIED`, `LOAN_RENEWED`.
- Reportes: medio de pago y saldo a favor en operaciones; cartera con estado, saldo a favor y mora; `GET /api/v1/reports/customer-debt`; `GET /api/v1/reports/expected-interest`.

**Frontend**
- Selector Efectivo/Banco al pagar; columnas "Medio" y "A favor" en pagos e historial; recibo con medio de pago y saldo a favor.
- Estado "Stand by" y "Renovado"; aviso en el detalle del préstamo; botones Renovar, Liquidar y Aplicar a capital.
- Vale con "Renueva" y "Efectivo entregado" / "Pagó el cliente".
- Reportes nuevos (deuda por cliente, interés esperado vs cobrado) y Kardex con `?customerId=`.

**Verificar después del deploy**
- [ ] Pago en efectivo y por banco; Balance del agente y Balance General suman solo efectivo.
- [ ] Pago menor a la cuota → préstamo en stand by con saldo a favor; no permite pagar.
- [ ] Liquidar un préstamo en stand by; Balance suma solo el efectivo cobrado.
- [ ] Aplicar a capital: cronograma con fechas corridas y una cuota más; préstamo vuelve a Activo.
- [ ] Renovar con resultado positivo y negativo; vales del Balance = efectivo entregado; factura Nubefact del préstamo nuevo.
- [ ] Notificaciones del admin para liquidar, aplicar a capital y renovar.
- [ ] Reportes: totales efectivo/banco, cartera, deuda por cliente, interés esperado e impresión.

**Pendiente (no bloquea el pase)**
- Nota de crédito en Nubefact por el interés facturado que no se cobra al renovar (y al anular préstamos). Confirmar con el contador.

## 12. Ajustes de reportes (09/12/2026)

Requiere V041 (paso 4).

- Préstamos desembolsados filtra por `start_date` (antes por `created_at`) y excluye préstamos extornados.
- Resumen financiero (corte = fin del rango, o hoy si el rango llega al futuro; sin mora):
  - Capital desembolsado: suma de préstamos con inicio en el rango.
  - Por cobrar: al corte, capital pendiente + interés de cuotas vencidas no pagado − saldo a favor, de todos los préstamos no extornados (incluye los de meses anteriores).
  - Total cobrado: capital + interés aplicados en el rango + saldo a favor generado (sin mora ni excedentes; en una renovación incluye la deuda cerrada con el préstamo nuevo).
  - Total a recuperar = por cobrar + cobrado = saldo anterior (por cobrar al día previo al rango) + desembolsado + intereses del periodo.
- Préstamos desembolsados muestra "Efectivo entregado" (`cash_disbursed`) por préstamo y en total; la fecha es la de inicio.
- Pagos recibidos excluye los registros con monto 0 (aplicar a capital y renovaciones donde el cliente no paga).
- Extornos filtra por `reversed_at` en hora de Lima (antes `updated_at` en UTC, que cambiaba al editar el préstamo).
- Préstamos desembolsados muestra "Cuotas pagadas" (pagadas/total del cronograma).
- Nueva sección y tarjeta "Préstamos cancelados": préstamos `PAID` o `RENEWED` cuyo último pago cae en el rango; muestra cómo se cerró (Pagado / Renovado → préstamo nuevo), interés y mora cobrados durante todo el préstamo y ganancia = interés + mora.

**Verificar**
- [ ] Reportes con "Hoy", "Esta semana" y un rango: las tarjetas de Préstamos, Pagos y Extornos cuentan solo lo de esas fechas.
- [ ] Extornar un préstamo y revisar que aparezca en Extornos del día, también después de las 7 p. m.

