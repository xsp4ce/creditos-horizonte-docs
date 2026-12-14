# Creditos Horizonte - Backend

## INSTRUCCIONES PARA CLAUDE

Cuando el usuario te pida leer este archivo en una nueva conversacion, leelo completo junto con DATABASE.md en la misma carpeta /docs. Con estos dos archivos tendras todo el contexto del proyecto para continuar desarrollando.

---

## PRINCIPIOS DE DESARROLLO (OBLIGATORIOS)

Todo el codigo de este proyecto DEBE seguir estos principios:

1. **100% Reactivo** - Spring WebFlux + Project Reactor. Nunca usar operaciones bloqueantes.
2. **Programacion funcional** - Mono/Flux chains, sin loops imperativos dentro del flujo reactivo.
3. **SOLID** - Single responsibility, Open/closed, Liskov, Interface segregation, Dependency inversion.
4. **Clean Code** - Nombres descriptivos, metodos cortos, responsabilidades claras.
5. **KISS** - Soluciones simples. No sobre-ingeniar.
6. **DRY** - No repetir logica. Extraer a constantes, helpers, o metodos compartidos.
7. **Nivel Senior** - Codigo de produccion, no prototipo.

### Reglas especificas del proyecto

- **log.info en cada metodo es INTENCIONAL** - Son para trazabilidad en produccion. NO eliminarlos ni sugerirlo.
- **concatMap (no flatMap)** dentro de transacciones R2DBC - Evita concurrencia en la misma conexion.
- **Mono.defer()** para lazy execution cuando hay variables locales (UUID.randomUUID(), mapper calls).
- **Mono.fromCallable()** en vez de thenReturn() - Para evaluacion en subscription-time, no assembly-time.
- **Persistable<UUID>** pattern en todas las entities via BaseEntity - Para controlar INSERT vs UPDATE en R2DBC.
- **@SuperBuilder + @NoArgsConstructor** en todas las entidades (BaseEntity + hijas). Usar builders para construccion, setters solo para updates de entidades existentes. @Builder.Default en BaseEntity.newEntity.
- **Datos sensibles siempre encriptados** - documentNumber, cardNumber, accountNumber -> AES-GCM + HMAC-SHA256.
- **SQL @Query con R2DBC: usar snake_case en columnas** - PostgreSQL convierte alias sin comillas a lowercase (`AS firstName` -> `firstname`), lo cual no matchea con campos camelCase de records Java. Usar nombres de columna directos en snake_case y Spring Data R2DBC los mapea automaticamente a los campos camelCase del record.
- **Netty macOS: classifier requerido** - La dependencia `netty-resolver-dns-native-macos` requiere `<classifier>osx-aarch_64</classifier>` en Apple Silicon.
- **Micrometer observation warnings** - Hay un bug conocido entre Spring Security observation y custom WebFilters con context-propagation. Se silencia con `io.micrometer.observation.contextpropagation: ERROR` en logging.level.
- **BigDecimal para calculos financieros** - Nunca usar double/float. Usar RoundingMode.HALF_UP y scale 2 para montos, scale 10 para tasas intermedias.
- **DatabaseClient para RETURNING** - Usar DatabaseClient directo (no @Modifying) cuando se necesita el valor retornado por RETURNING (ej: incremento atomico de secuencias). @Modifying devuelve el count de filas afectadas, no el valor del RETURNING.

---

## STACK TECNOLOGICO

| Tecnologia | Version | Uso |
|---|---|---|
| Java | 21 | Lenguaje |
| Spring Boot | 4.0.2 | Framework |
| Spring WebFlux | (Boot managed) | Web reactivo |
| Spring Data R2DBC | (Boot managed) | Acceso a BD reactivo |
| PostgreSQL | (runtime) | Base de datos |
| r2dbc-postgresql | (runtime) | Driver reactivo PostgreSQL |
| Spring Security + OAuth2 | (Boot managed) | Autenticacion JWT |
| Lombok | (optional) | Reducir boilerplate |
| Bucket4j | 8.16.0 | Rate limiting |
| Caffeine | (Boot managed) | Cache para rate limit buckets |
| Micrometer context-propagation | (Boot managed) | Propagacion MDC en reactivo |
| Netty DNS macOS | 4.2.9.Final | Resolver DNS nativo en macOS |
| Log4j2 + Logstash | (Boot managed) | Logging estructurado JSON |
| OpenPDF | 1.3.35 | Generacion de PDFs (vale, recibo, devolucion) |
| AWS SDK v2 | 2.25.40 | Cliente S3 para Cloudflare R2 |
| Spring AOP | (Boot managed) | Logging en controllers via aspect |

---

## ARQUITECTURA

```
Controller -> Service -> UseCase -> Repository
                |
            Validator
```

### Capas

1. **API Layer** (`<module>/api/`)
   - `controller/` - REST controllers
   - `dto/request/` - Request DTOs (records con Bean Validation)
   - `dto/response/` - Response DTOs (records)

2. **Service Layer** (`<module>/service/`)
   - Orquesta validacion + actor + use case
   - NO contiene logica de negocio directa

3. **Use Case Layer** (`<module>/usecase/`)
   - Contiene la logica de negocio
   - Maneja transacciones (TransactionalOperator)
   - Un use case por operacion

4. **Validation Layer** (`<module>/validation/`)
   - Validaciones de negocio reactivas (Mono<Void>)
   - Complementa las Bean Validation del DTO

5. **Repository Layer** (`<module>/repository/`)
   - `entity/` - Entidades con @Table, @Column, extienden BaseEntity, @SuperBuilder + @NoArgsConstructor
   - `r2dbc/` - Interfaces ReactiveCrudRepository
   - `mapper/` - Mappers request->entity (builders para crear, setters para actualizar)
   - `dto/` - DTOs internos del repository (para queries custom)
   - `query/` - Constantes SQL para @Query
   - `persister/` - Componentes de persistencia reutilizables

6. **Shared** (`shared/`)
   - `constants/` - Todas las constantes del proyecto
   - `exception/` - Excepciones + GlobalExceptionHandler
   - `exception/mapper/` - Mapeo de excepciones de BD
   - `repository/entity/` - BaseEntity abstracta
   - `security/` - ActorProvider (obtiene usuario autenticado)
   - `util/` - CryptoService interface + Sha256CryptoService
   - `storage/` - R2Config, R2Properties, StorageService (Cloudflare R2 via AWS SDK)
   - `aop/` - ControllerLoggingAspect
   - `web/` - WebFilters (CorrelationID, RateLimit)

---

## CONFIGURACION (application.yml)

```yaml
spring:
  r2dbc:
    url: ${DB_URL:r2dbc:postgresql://localhost:5432/horizonte}
    username: ${DB_USERNAME:horizonte}
    password: ${DB_PASSWORD:horizonte}
    pool: initial-size=5, max-size=20, max-idle-time=30m, max-life-time=60m
  security:
    oauth2:
      resourceserver:
        jwt:
          issuer-uri: ${OKTA_ISSUER_URI:https://web.issuer.com/}
  reactor:
    context-propagation: auto

app:
  crypto:
    aes-key: ${CRYPTO_AES_KEY}        # Base64, 32 bytes exactos
    hmac-key: ${CRYPTO_HMAC_KEY}       # Base64, minimo 32 bytes
  cors:
    allowed-origins: ${CORS_ALLOWED_ORIGINS:http://localhost:3000}
  timezone: ${APP_TIMEZONE:America/Lima}
  rate-limit:
    requests-per-minute: ${RATE_LIMIT_RPM:60}
  nubefact:
    url: ${NUBEFACT_URL}
    token: ${NUBEFACT_TOKEN}
    serie-boleta: ${NUBEFACT_SERIE_BOLETA:BBB1}
    serie-factura: ${NUBEFACT_SERIE_FACTURA:FFF1}
    default-address: ${NUBEFACT_DEFAULT_ADDRESS:Lima, Peru}
  r2:
    endpoint: ${R2_ENDPOINT}
    access-key: ${R2_ACCESS_KEY_ID}
    secret-key: ${R2_SECRET_ACCESS_KEY}
    bucket: ${R2_BUCKET}
    presigned-expiry-minutes: ${R2_PRESIGNED_EXPIRY_MINUTES:60}

# Health probes: /actuator/health/liveness, /actuator/health/readiness
# Logging: JSON estructurado (logstash format)
# Shutdown: graceful con 30s timeout
```

### Variables de entorno requeridas en produccion

| Variable | Descripcion |
|---|---|
| SPRING_PROFILES_ACTIVE | `prod` en Railway. Con `dev` (default) `GET /loans/{id}` acepta `asOfDate` |
| DB_URL | URL R2DBC de PostgreSQL: `r2dbc:postgresql://host:puerto/bd`, sin usuario ni password |
| DB_USERNAME | Usuario de BD |
| DB_PASSWORD | Password de BD |
| OKTA_ISSUER_URI | URI del issuer JWT (Auth0: `https://auth.creditoshorizonte.com/`) |
| CRYPTO_AES_KEY | Llave AES-256 en Base64 (32 bytes) |
| CRYPTO_HMAC_KEY | Llave HMAC-SHA256 en Base64 (min 32 bytes) |
| CORS_ALLOWED_ORIGINS | Origenes CORS permitidos (prod: `https://www.creditoshorizonte.com`; default `http://localhost:3000`) |
| APP_TIMEZONE | Timezone (default: America/Lima) |
| RATE_LIMIT_RPM | Requests por minuto por IP (default: 60) |
| NUBEFACT_URL | URL API NubeFact con RUC del emisor |
| NUBEFACT_TOKEN | Token de autorizacion NubeFact |
| NUBEFACT_SERIE_BOLETA | Serie de boleta registrada en NubeFact (pruebas: BBB1). **Definirla siempre**: el default de application.yml es FFF1 |
| NUBEFACT_SERIE_FACTURA | Serie de factura registrada en NubeFact (pruebas: FFF1) |
| NUBEFACT_DEFAULT_ADDRESS | Direccion por defecto para clientes sin domicilio |
| R2_ENDPOINT | Endpoint Cloudflare R2 (formato S3-compatible) |
| R2_ACCESS_KEY_ID | Access key de R2 |
| R2_SECRET_ACCESS_KEY | Secret key de R2 |
| R2_BUCKET | Nombre del bucket R2 |
| R2_PRESIGNED_EXPIRY_MINUTES | Expiracion de URLs presignadas (default: 60) |

- El backend corre en **Railway** (UTC) y los valores de las variables estan alli.
- Sin `CRYPTO_AES_KEY`/`CRYPTO_HMAC_KEY` validas (Base64, sin `\` ni `;`) la app no arranca (`sha256CryptoService`). Si `DB_URL` no empieza con `r2dbc:` falla `r2dbcEntityTemplate`.
- Variables con nombres viejos (`ENCRYPTION_KEY`, `PGHOST`, `OKTA_ISSUER`, `NUBEFACT_API`, `SPRING_PROFILE`) no las lee el codigo actual.
- La cuenta de Nubefact configurada es **de pruebas** (demo): lo emitido no tiene validez legal. Al pasar a produccion, cambiar las series a las reales (ej: F001/B001, ya creadas en `loan_invoice_series`), confirmar que esten registradas en Nubefact y revisar el CDR del primer comprobante real.
- **Seguridad pendiente:** las credenciales de produccion se compartieron en un chat. Rotar la contrasena de la BD, el token de Nubefact y las claves de R2. Las claves AES/HMAC no se pueden rotar sin migrar los datos cifrados.

---

## DESPLIEGUE (Railway + Cloudflare)

Estado al 26/10/2026: produccion funcionando en `https://www.creditoshorizonte.com`.

| Servicio | Build | Notas |
|---|---|---|
| Backend | Nixpacks + Maven | `nixpacks.toml` fija `NIXPACKS_JDK_VERSION = "21"` (Nixpacks usa JDK 17 por defecto). Maven compila los tests aunque se use `-DskipTests`, asi que deben compilar (`spring-boot-starter-webflux-test`, `org.springframework.boot.webflux.test.autoconfigure.WebFluxTest`) |
| Frontend | Nixpacks + **pnpm** | Railway usa `pnpm i --frozen-lockfile` porque existe `pnpm-lock.yaml`. Al cambiar dependencias actualizar **los dos** lockfiles (`package-lock.json` y `pnpm-lock.yaml`, con `corepack pnpm@9 install --lockfile-only`). `next build` corre lint y `tsc`: cualquier error de tipos tumba el deploy |
| PostgreSQL | Railway | BD de produccion nueva (ver DATABASE.md) |

- **`NEXT_PUBLIC_BACKEND_URL`** (frontend): URL **publica** del backend con `https://` y sin `/` final. Se graba en el build (redeploy tras cambiarla). No puede ser `*.railway.internal`: las llamadas salen del navegador. `lib/axios.ts` lanza error en produccion si falta (antes caia en `localhost:8080`).
- **Red privada** (`*.railway.internal`): solo para backend → BD en `DB_URL` (puerto interno 5432), si estan en el mismo proyecto/entorno.
- **Cloudflare**: proxy del dominio. Inserta el beacon de Web Analytics (`static.cloudflareinsights.com`); los bloqueadores lo marcan `ERR_BLOCKED_BY_CLIENT`, es inofensivo. Puede cachear respuestas de error (ej: un 404 de Railway en `/favicon.ico` durante un deploy); se limpia con Purge Cache.
- **Nubefact**: produccion usa la misma cuenta de pruebas por ahora.
- **Credenciales pendientes de rotar** (se compartieron en chats): contrasenas de las BD, token de Nubefact y claves de R2. `CRYPTO_*` solo se pueden cambiar mientras la BD de produccion no tenga clientes.

---

## SEGURIDAD

### Autenticacion
- OAuth2 JWT via Okta
- Claim de roles: `https://www.creditoshorizonte.com/roles`
- Se convierten a `ROLE_XXX` de Spring Security

### Roles
- **ADMIN** - Acceso total
- **AGENT** - Acceso operativo (pagos, consultas, registros diarios)
- Definidos en `Roles.java` con expresiones SpEL:
  - `hasRole('ADMIN')` → `Roles.HAS_ADMIN`
  - `hasAnyRole('ADMIN', 'AGENT')` → `Roles.HAS_ADMIN_OR_AGENT`

### Seguridad de endpoints
- `/actuator/health/**`, `/actuator/info` → publico
- `/api/**` → autenticado
- Todo lo demas → denegado
- CSRF deshabilitado (API stateless)
- CORS configurado

### Proteccion de datos
- **AES-GCM 256-bit** para encriptacion de campos sensibles
- **HMAC-SHA256** para hashing (constraints de unicidad en BD)
- Campos encriptados: documentNumber, cardNumber, accountNumber
- Campos hasheados: documentNumberHash, cardNumberHash, accountNumberHash
- Masking en responses: `****` + ultimos 4 digitos (MaskUtil)
- MaskUtil.decryptAndMask(): null-safe + try-catch con IllegalStateException si falla desencriptacion

### Rate Limiting
- Por IP del cliente (X-Forwarded-For o remote address)
- Bucket4j con Caffeine cache (10,000 buckets max, 5min expiry)
- Solo aplica a `/api/**`
- Header de respuesta: `X-RateLimit-Remaining`
- 429 Too Many Requests con `Retry-After: 60`

### Correlation ID
- Header: `X-Correlation-ID`
- Se genera UUID si no viene en request
- Se propaga via MDC + Reactor Context
- Incluido en todas las respuestas de error

---

## MODULO: CUSTOMERS

### Endpoints

#### POST /api/v1/customers
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: CreateCustomerRequest
- **Output**: CustomerResponse (201 Created)
- **Flujo**: Controller -> Service -> Validator -> ActorProvider -> CreateCustomerUseCase
- **Transaccional**: Si
- **Errores**: 400, 409 (duplicado), 422 (negocio), 500
- **Validaciones (CustomerValidator)**, aplicadas también en PUT:
  - Edad mínima 18 años (fecha de hoy en `America/Lima`) -> `CUSTOMER_UNDERAGE`
  - Documento: tipo soportado (`DocumentType`: DNI 8, RUC 11, PAS 9, CEX 9 dígitos), dígito verificador obligatorio solo para DNI, emisión <= hoy y >= nacimiento, vencimiento > hoy y > emisión
  - Garante (`guarantorId`, opcional): existe, está ACTIVE (solo si es nuevo o cambió) y no es el mismo cliente
  - Dirección: el distrito pertenece a la provincia y la provincia al departamento (`CatalogRepository.existsLocation`)
  - Referencias: mínimo 1; tipo activo en `reference_types`; Persona (id 1) exige nombre y teléfono de 9 dígitos, el resto exige `detail`
  - Carta notarial (opcional): tipo soportado (`NotarialLetterType`); PFR y RPP exigen `registrationDate` (fecha de registro en PFR, fecha de ingreso en RPP; <= hoy, >= nacimiento); solo PFR exige fecha de expiración (> hoy, > registro)
  - Carta poder (opcional): si viene, exige `registrationNumber` (máx. 100); `revoked` indica si fue revocada (default false, columna `power_letter_revoked`, V024)
  - Información laboral: `contractTypeId` y `workplaceTypeId` siempre; datos de la empresa (nombre, dirección, referencia; máx. 255 c/u) siempre obligatorios; el resto según el tipo de trabajo (enum `WorkplaceType`: `isGer`, `isEdu`, `isGob`, `requiresPersonalIdentificationCode`, `requiresDetail`):
    - GER (1): número modular e `educationInstitutionTypeId` obligatorios; NEXUS opcional
    - EDU (2): `ugelTypeId`, `titleTypeId`, número modular y NEXUS obligatorios, solo letras y números
    - PNP (4) y MIN (5): `personalIdentificationCode` obligatorio, alfanumérico, máx. 50
    - GOB (6): número modular obligatorio
    - Tipo nuevo creado en Sistema: `employmentDetail` obligatorio, máx. 255
    - Límites: número modular 50, NEXUS 50, UGEL texto 150 (iguales en front, back y BD)
  - Información financiera: `bankTypeId`, `accountTypeId` y `accountNumber` a nivel de `financialInfo`; exactamente 2 tarjetas (1 PRIMARY + 1 ADDITIONAL), no vencidas; ADDITIONAL exige `holderDocument`
- **Normalización en los records del request**: nombres sin espacios sobrantes; campos que no aplican al tipo (dígito verificador, datos de referencia, fecha de expiración de carta notarial RPP) se descartan sin error
- **Errores de validación**: `message` puede venir como objeto campo → mensaje (el frontend lo maneja en `combobox-customer.tsx`)

#### GET /api/v1/customers
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: page (default 0), size (default 20), status (default "ACTIVE")
- **Output**: CustomerPageResponse (200 OK)
- **SQL**: JOIN customers + customer_documents + customer_employment_info + customer_legal_documents
- **Paginacion**: LIMIT/OFFSET, ORDER BY created_at DESC

#### GET /api/v1/customers/{id}
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: CustomerDetailResponse (200 OK)
- **Mono.zip()**: Carga customer + 8 sub-entidades en paralelo (incluye `financialInfo` con sus tarjetas y el garante con nombre y documento)
- **Errores**: 404, 500

#### PUT /api/v1/customers/{id}
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: UpdateCustomerRequest (incluye version para optimistic locking)
- **Output**: CustomerResponse (200 OK)
- **Transaccional**: Si
- **Estrategia**: Entidades 1:1 se actualizan, N:N se borran y reinsertan
- **Errores**: 400, 404, 409, 422, 500

#### PATCH /api/v1/customers/{id}/status
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ChangeStatusRequest (status, version)
- **Output**: 204 No Content
- **Status permitidos**: ACTIVE, ARCHIVED

#### GET /api/v1/customers/search
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: q (min 3 chars), limit (default 10)
- **Output**: List<CustomerSearchResponse>
- **Busqueda**: ILIKE por nombre OR hash exacto por documento
- **Uso**: Autocomplete para seleccionar garante (formulario de cliente y de préstamo)

---

## MODULO: LOANS

### Endpoints

#### POST /api/v1/loans
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: CreateLoanRequest
- **Output**: LoanResponse (201 Created)
- **Transaccional**: Si
- **Persistencia**: loan + installments (tabla francesa, vencimientos cada 30 dias) + cost items (snapshot) + invoice (PENDING) + PDF del vale en R2 (`vales/P0001.pdf`)
- **Tasa**: `tcem` del request (tasa mensual editable, > 0 y <= 1); si no viene, la TCEM activa de Sistema. `penalty_rate` copiada de loan_rate_config. Ambas quedan fijadas en el prestamo
- **Cargos**: se escalan al interes total del cronograma, `totalInterest / (amount * tcemPorDefecto)` (ver DATABASE.md, `loan_charge_config`)
- **Comprobante**: `documentType` NUBEFACT o INTERNO (ver Facturacion electronica)
- **Codigo**: Generado atomicamente desde loan_code_sequences (prefix 'P')
- **Invoice async**: Dispara GenerateInvoiceUseCase fire-and-forget (Schedulers.boundedElastic()). Si falla, el prestamo igual queda creado y el comprobante en ERROR

#### GET /api/v1/loans
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: page, size, status (default "ACTIVE"), customerId (opcional, filtro adicional)
- **Output**: LoanPageResponse

#### GET /api/v1/loans/{id}
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: asOfDate (opcional)
- **Output**: LoanDetailResponse
- **Schedule**: planned (BD) + current (calculo diario dinamico)

#### GET /api/v1/loans/concepts
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: Constantes del modulo de prestamos (tasas, cargos actuales)

#### GET /api/v1/loans/invoices
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: paginacion
- **Output**: Lista paginada de comprobantes

#### GET /api/v1/loans/{id}/invoice
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: LoanInvoiceResponse

#### POST /api/v1/loans/{id}/invoice/retry
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: LoanInvoiceResponse con el estado final
- **Use case**: LoanRetryInvoiceUseCase
- **Validacion**: solo comprobantes en ERROR
- **Logica**: toma el siguiente numero libre de la serie, reenvia a Nubefact y espera la respuesta
- **Frontend**: boton "Reintentar emision" en la tarjeta del comprobante

#### PATCH /api/v1/loans/{id}/observations
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ObservationsRequest (`observations`, max. 500; vacio o null las borra)
- **Efecto**: actualiza `loans.observations` y regenera el PDF del vale en la misma ruta de R2

#### GET /api/v1/loans/{id}/vale/download
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: URL presignada de R2 para descargar el PDF del vale
- **Expiracion**: R2_PRESIGNED_EXPIRY_MINUTES

#### PATCH /api/v1/loans/{id}/installments/{number}/discount
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ApplyInstallmentDiscountRequest
- **Output**: 204 No Content
- **Para quitar descuento**: enviar amount: 0

#### PATCH /api/v1/loans/{id}/reverse
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: 204 No Content
- **Validacion**: loan existe, status=ACTIVE, ninguna cuota PAID
- **Efecto**: Loan + cuotas -> REVERSED

---

## MODULO: PAYMENTS (separado del modulo loan)

### Endpoints

#### PATCH /api/v1/payments/{id}/pay
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: PaymentCreateRequest (amount, paidDate, observations opcional max. 500)
- **Output**: PaymentCreateResponse
- **Logica**: Distribuye monto por cuotas en orden: mora -> interes -> capital
- **Codigo pago**: Generado desde loan_code_sequences (prefix 'R')
- **PDF recibo**: Generado y subido a R2, clave guardada en recibo_pdf_key
- **Si surplus**: Crea registro en loan_refunds con status='INDEBIDO', genera codigo 'I'
- **Loan PAID**: Si outstanding_balance <= 0, status del loan cambia a PAID

#### GET /api/v1/payments
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: Lista paginada de pagos

#### GET /api/v1/payments/{id}/history
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: List<PaymentHistoryResponse>

#### GET /api/v1/payments/surpluses
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: List<SurplusPaymentResponse>
- **Nota**: Debe estar definido ANTES de /{id}/... en el controller para evitar que Spring interprete "surpluses" como UUID

#### PATCH /api/v1/payments/{paymentId}/observations
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ObservationsRequest
- **Efecto**: actualiza `loan_payments.observations` y regenera el PDF del recibo

#### GET /api/v1/payments/{paymentId}/recibo/download
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: URL presignada de R2 para descargar el PDF del recibo

---

## MODULO: REFUNDS

### Endpoints

#### PATCH /api/v1/refunds/{id}/devuelto
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ObservationsRequest (opcional)
- **Efecto**: Cambia status del refund a 'DEVUELTO', reemplaza el codigo 'I' por uno con prefix 'D', guarda las observaciones, genera PDF devolucion y lo sube a R2
- **Validacion**: 409 si ya esta DEVUELTO

#### PATCH /api/v1/refunds/{id}/observations
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: ObservationsRequest
- **Efecto**: actualiza `loan_refunds.observations`; regenera el PDF solo si ya esta DEVUELTO

#### GET /api/v1/refunds/{id}/devolucion/download
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: URL presignada de R2 para descargar el PDF de devolucion

---

## MODULO: SIMULATOR

### Endpoints

#### POST /api/v1/simulator
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: query params amount, term, startDate y tcem (opcional, > 0 y <= 1; si no viene se usa la TCEM de Sistema)
- **Output**: LoanSimulationResponse
- **Calculo**: Tabla francesa + desglose de costos con tasas activas de BD
- **Frontend**: tasa mensual editable (precargada con la TCEM de Sistema), igual que en Nuevo prestamo

#### POST /api/v1/simulator/pdf
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: los mismos query params que `/simulator`
- **Output**: `application/pdf` (attachment `simulacion-<startDate>.pdf`), formato ticket como el vale (SimulationPdfBuilder): condiciones, desglose, total a pagar, cronograma y aviso "Documento referencial"
- **Use case**: SimulatorPdfUseCase (OpenPDF en boundedElastic)
- **Frontend**: boton "Descargar PDF" (se guarda en la carpeta de descargas del navegador) y "Imprimir ticket" (`features/simulator/simulation-print-ticket.ts`, 32 caracteres)

---

## MODULO: AGENT

### Endpoints

#### GET /api/v1/agents
- **Rol**: HAS_ADMIN_OR_AGENT
- **Params**: month (formato yyyy-MM)
- **Output**: Lista de registros diarios del mes

#### POST /api/v1/agents
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: CreateAgentDailyRecordRequest
- **Output**: AgentDailyRecordResponse (201)
- **Constraint**: UNIQUE(agent_sub, date)

#### PUT /api/v1/agents/{id}
- **Rol**: HAS_ADMIN_OR_AGENT
- **Input**: UpdateAgentDailyRecordRequest
- **Output**: AgentDailyRecordResponse

---

## MODULO: BALANCE

### Endpoints

#### GET /api/v1/balances
- **Params**: month (formato yyyy-MM)
- **Output**: Lista de balances del mes

#### GET /api/v1/balances/{id}
- **Output**: BalanceDailyRecordResponse (con income lines y expense lines)

#### POST /api/v1/balances
- **Input**: CreateBalanceRequest
- **Output**: BalanceDailyRecordResponse (201)
- **Constraint**: UNIQUE(agent_sub, date)

#### PUT /api/v1/balances/{id}
- **Input**: UpdateBalanceRequest
- **Output**: BalanceDailyRecordResponse

#### POST /api/v1/balances/{id}/income-lines
- **Input**: CreateIncomeLineRequest
- **Output**: BalanceDailyRecordResponse actualizado

#### DELETE /api/v1/balances/{id}/income-lines/{lineId}
- **Output**: BalanceDailyRecordResponse actualizado

#### POST /api/v1/balances/{id}/expense-lines
- **Input**: CreateExpenseLineRequest
- **Output**: BalanceDailyRecordResponse actualizado

#### DELETE /api/v1/balances/{id}/expense-lines/{lineId}
- **Output**: BalanceDailyRecordResponse actualizado

---

## MODULO: CASHBOX

### Endpoints

#### GET /api/v1/cash-boxes
- **Params**: month (formato yyyy-MM)
- **Output**: Lista de arqueos del mes

#### POST /api/v1/cash-boxes
- **Input**: CreateCashBoxRequest (cantidades por denominacion)
- **Output**: CashBoxResponse (201)

#### PUT /api/v1/cash-boxes/{id}
- **Input**: UpdateCashBoxRequest
- **Output**: CashBoxResponse

---

## MODULO: REPORTS

### Endpoints

#### GET /api/v1/reports/daily-operations
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: Reporte de operaciones del dia

#### GET /api/v1/reports/pending-portfolio
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: Cartera pendiente (prestamos activos con cuotas vencidas)

---

## MODULO: STATUS REPORTS (Reporte de estado)

Solo ADMIN: el endpoint usa `HAS_ADMIN`, la página `/dashboard/status-report` redirige a `/dashboard/home` si el usuario no es ADMIN y el sidebar oculta la opción (`adminOnly`).

### Endpoints

#### GET /api/v1/status-reports?year=&month=
- **Rol**: HAS_ADMIN
- **Output**: StatusReportResponse (items, totales y cantidad por estado). Mes inválido → 400.

### Reglas
- Préstamos del mes: activos en algún momento del mes. `status <> 'REVERSED'`, `start_date` ≤ fin de mes y, si está PAID o RENEWED, su último pago (fecha de cierre) ≥ inicio de mes.
- Monto = `total_payment` (capital + intereses proyectados). Cuota = `monthly_payment`.
- Estado (por la cuota del mes):
  - RENEWED (Renovado): préstamo RENEWED cuya renovación cae en el mes.
  - PAID (Cancelado): préstamo PAID cerrado en el mes, o todas sus cuotas con vencimiento en el mes están PAID con `paid_date` ≤ fin de mes.
  - PENDING (Pendiente): todo lo demás (incluye stand by y préstamos sin cuota que venza en el mes).
- Importe: solo se llena la columna del estado.
  - Cancelado y pendiente: monto del último pago con `amount > 0` y `paid_date` ≤ fin de mes (0 si no hay).
  - Renovado: deuda cerrada por la renovación = `total_applied + credit_amount` del pago de renovación (capital + interés + mora pendientes − saldo a favor).
- Total clientes = número de filas (un cliente con dos préstamos cuenta dos veces).

---

## MODULO: KARDEX

### Endpoints

#### GET /api/v1/kardexes/{id}
- **Rol**: HAS_ADMIN_OR_AGENT
- **Output**: Kardex (KardexGetUseCase)
- **Totales**:
  - Deuda actual: lo pagado a los prestamos activos + lo que costaria liquidar hoy sus cuotas pendientes (interes y mora a hoy, con `app.timezone`)
  - Pagado a los prestamos activos (monto aplicado, sin excedentes). En el frontend la tarjeta se llama "Saldo pendiente" (nombre elegido por el cliente, pendiente de revisar)
  - Devoluciones pendientes: suma de devoluciones INDEBIDO
- **Movimientos**: pagos y devoluciones traen `loanId` y `loanCode`; los de prestamo traen `loanTotalPayment`
- **Frontend**: filtros en el navegador (tipo, orden, prestamo, rango de fechas) que no cambian los totales

---

## MODULO: SYSTEM

### Endpoints (configuracion del sistema, tipicamente solo ADMIN)

#### GET /api/v1/system/rates
- **Output**: Lista de loan_rate_config (todas las tasas)

#### PUT /api/v1/system/rates/{code}
- **Input**: UpdateRateRequest
- **Output**: RateConfigResponse
- **Logica**: Desactiva la tasa activa anterior con ese code, crea nueva con active=true

#### GET /api/v1/system/charges
- **Output**: Lista de loan_charge_config activos

#### POST /api/v1/system/charges
- **Input**: CreateChargeRequest
- **Output**: ChargeConfigResponse (201)

#### PUT /api/v1/system/charges/{id}
- **Input**: UpdateChargeRequest
- **Output**: ChargeConfigResponse

#### DELETE /api/v1/system/charges/{id}
- **Output**: 204 No Content (soft delete: active=false)

#### GET /api/v1/system/invoice-series
- **Output**: Lista de loan_invoice_series

---

## MODULO: CATALOG

### Endpoints (datos de lookup para formularios)

#### GET /api/v1/catalogs/document-types
#### GET /api/v1/catalogs/bank-types
#### GET /api/v1/catalogs/account-types
#### GET /api/v1/catalogs/contract-types
#### GET /api/v1/catalogs/workplace-types
#### GET /api/v1/catalogs/notarial-letter-types
#### GET /api/v1/catalogs/reference-types
#### GET /api/v1/catalogs/education-institution-types
#### GET /api/v1/catalogs/ugel-types
#### GET /api/v1/catalogs/title-types
#### GET /api/v1/catalogs/departments
#### GET /api/v1/catalogs/provinces?departmentId={id}
#### GET /api/v1/catalogs/districts?provinceId={id}

Todos devuelven listas de items activos con `id`, `code`, `description`. Los tipos de catalogo se editan en Sistema (`SystemCatalogRepository`, limitado a 10 entradas por `Map.of`; el proximo catalogo exige `Map.ofEntries`). Al guardar en Sistema el frontend invalida tambien el cache del formulario (`['catalog', type]`).

---

## DTOs PRINCIPALES

### CreateLoanRequest
```
customerId: @NotNull UUID
amount: @NotNull @Min(1) BigDecimal
term: @NotNull @Min(1) int
startDate: @NotNull LocalDate
documentType: @NotNull @Pattern(NUBEFACT|INTERNO) String
tcem: @DecimalMin(0, exclusivo) @DecimalMax(1) BigDecimal (opcional)
observations: @Size(max=500) String (opcional)
```

### LoanResponse (POST output)
```
id: UUID
customerId: UUID
code: String
amount: BigDecimal
term: int
startDate: LocalDate
tcem: BigDecimal
monthlyPayment: BigDecimal
status: String
createdAt: Instant
version: Long
```

### LoanDetailResponse (GET /{id} output)
```
id: UUID
customerId: UUID
code: String
amount: BigDecimal
term: int
startDate: LocalDate
tcem: BigDecimal
monthlyPayment: BigDecimal
totalPayment: BigDecimal
totalInterest: BigDecimal
outstandingBalance: BigDecimal
status: String
createdAt: Instant
version: Long
schedule: List<InstallmentDetail>
  number: int
  dueDate: LocalDate
  status: String (PENDING, PAID, PARTIAL, REVERSED)
  paidAmount: BigDecimal (nullable)
  paidPenalty: BigDecimal (nullable)
  paidInterest: BigDecimal (nullable)
  paidPrincipal: BigDecimal (nullable)
  paidDate: LocalDate (nullable)
  planned:
    payment, principal, interest, balance: BigDecimal
  current:
    payment, principal, interest: BigDecimal
    penalty: BigDecimal (mora si vencida)
    discount: BigDecimal
    amountDue: BigDecimal (payment + penalty - discount, min 0)
    balance: BigDecimal
costBreakdown:
  disbursement, disbursementCommission, netDisbursement: BigDecimal
  charges: List<CostItem> (name, rate, base, igv, total)
  totalRate, totalBase, totalIgv, totalCharges, totalPayable, tcem: BigDecimal
```

### LoanSimulationResponse
```
amortization:
  tcem: BigDecimal
  monthlyPayment: BigDecimal
  totalPayment: BigDecimal
  totalInterest: BigDecimal
  schedule: List<Installment> (number, dueDate, payment, principal, interest, balance)

costBreakdown:
  disbursement: BigDecimal
  disbursementCommission: BigDecimal
  netDisbursement: BigDecimal
  charges: List<ChargeItem> (name, rate, base, igv, total)
  totalRate, totalBase, totalIgv, totalCharges, totalPayable, tcem: BigDecimal
```

### PaymentCreateRequest
```
amount: @NotNull @Min(1) BigDecimal
paidDate: @NotNull LocalDate
observations: @Size(max=500) String (opcional)
```

### PaymentCreateResponse
```
paymentId: UUID
paymentCode: String
payments: List<InstallmentPayment>
  number: int
  penaltyApplied, interestApplied, principalApplied, totalApplied: BigDecimal
  status: String (PAID | PARTIAL)
totalApplied: BigDecimal
surplus: BigDecimal
outstandingBalance: BigDecimal
```

### SurplusPaymentResponse
```
id: UUID
loanId: UUID
code: String
customerFullName: String
documentNumber: String (masked)
amount: BigDecimal
paidDate: LocalDate
surplus: BigDecimal
createdAt: Instant
createdBy: String
```

### LoanInvoiceResponse
```
id: UUID
loanId: UUID
serie: String
numero: int
tipoComprobante: int
documentType: String
status: String (PENDING | ISSUED | ERROR)
totalGravada, totalIgv, total: BigDecimal (nullable)
nubefactEnlace, enlacePdf, enlaceXml, enlaceCdr: String (nullable)
aceptadaPorSunat: Boolean (nullable)
sunatDescription: String (nullable)
errorMessage: String (nullable)
createdAt: Instant
```

---

## LOGICA DE PRESTAMO

### Tabla francesa (amortizacion)
- Cuota fija: `PMT = P * [r(1+r)^n] / [(1+r)^n - 1]`
- r = tcea_mensual (obtenida de loan_rate_config donde code='TCEA' o similar)
- Ultima cuota ajustada para dejar balance en 0

### Calculo planned vs current
- **Planned**: Tabla francesa original, guardada en loan_installments al crear
- **Current** (`LoanCalculator.calculateCurrentSchedule`): recalculado a la fecha de pago o consulta:
  - Interes: si pasaron 20 dias o mas desde la cuota anterior, el mes completo; si menos, proporcional a los dias
  - Cuota cuyo periodo todavia no empezo: interes 0 (adelantarla cuesta solo su capital). Corregido el 11/10/2026, antes daba interes negativo
  - Mora: interes moratorio diario sobre el capital de la cuota vencida (tasa diaria = penaltyRate / 36500)
  - Descuento: se resta si se aplico a la cuota
- **Pago adelantado**: paga menos interes que el planeado (ej: P0001, total planeado S/ 1,100, se termino de pagar con S/ 1,000)

### Pagos
- Orden por cuota: mora -> interes -> capital
- Si cuota queda PAID: se resta el planned_principal completo del outstanding_balance (incluye porcion condonada)
- Si queda PARTIAL: solo se resta el principal efectivamente pagado
- Loan PAID cuando outstanding_balance <= 0

### Codigos (loan_code_sequences)
- Loans: `P` + numero con padding (ej: `P0001`)
- Payments (recibos): `R` + numero (ej: `R0042`)
- Excedentes indebidos: `I` + numero (ej: `I0003`)
- Devoluciones (al marcar devuelto): `D` + numero (ej: `D0007`), reemplaza al codigo `I`
- Incremento atomico con DatabaseClient RETURNING

### Facturacion electronica (NubeFact)
- Se crea invoice con status=PENDING al crear el prestamo, por el **interes planeado**
- GenerateInvoiceUseCase se dispara async (fire-and-forget, Schedulers.boundedElastic())
- Serie y tipo los decide `InvoiceSeriesService`:
  - Nubefact: id=2 (RUC) -> serieFactura -> tipoComprobante=1; otros -> serieBoleta -> tipoComprobante=2 (antes se deducia por nombre de serie y todo salia como factura)
  - Interno: serie propia `INT1`, tipoComprobante=0, no consume numeros de Nubefact
- Numero: `UPDATE loan_invoice_series SET ultimo_numero = ultimo_numero + 1 ... RETURNING`
- OK: status=ISSUED, se guardan enlaces
- Error: status=ERROR, se guarda error_message; se reintenta con `POST /loans/{id}/invoice/retry`
- "Aceptada con observaciones" en la cuenta demo: las observaciones del CDR (`<cbc:Note>` en `enlace_del_cdr`) son solo el aviso de demo
- Consulta de solo lectura: operacion `consultar_comprobante`. Responde `codigo 24` tanto si el documento no existe como si la serie no esta registrada, asi que no sirve para validar series
- PREREQUISITO: loan_invoice_series debe tener fila con las series configuradas en env vars y con INT1
- **Decision abierta**: emitir por el interes planeado declara mas de lo cobrado si el cliente paga antes. Opciones enviadas al cliente: (1) comprobante en cada pago por el interes cobrado (recomendada, dato en `loan_payment_details`), (2) al crear + nota de credito, (3) en cada vencimiento. Pendiente tambien la respuesta del contador (IGV en todos los conceptos, facturar mora, que hacer con comprobantes ya emitidos como P0002)

### PDFs y almacenamiento R2
- **Vale** (desembolso): generado al crear prestamo, subido a R2, clave en `loans.vale_pdf_key`
- **Recibo** (pago): generado al procesar pago, clave en `loan_payments.recibo_pdf_key`
- **Devolucion**: generado al marcar refund como devuelto, clave en `loan_refunds.devolucion_pdf_key`
- **Observaciones**: vale, recibo y devolucion imprimen `observations` antes de la firma (`PdfRenderUtil.addObservations`; en tickets del frontend `lib/ticket-text.ts`, corte a 32 caracteres). Si esta vacio no se imprime. Al editarlas se regenera el PDF en la misma ruta
- Acceso via URLs presignadas con expiracion configurable (R2_PRESIGNED_EXPIRY_MINUTES)

---

## MANEJO DE ERRORES

### Flujo de excepciones
```
DataIntegrityViolationException
  -> ExceptionMapper::mapDataIntegrityError (onErrorMap)
    -> CustomerAlreadyExistsException (409) si constraint de documento unico
    -> InvalidCustomerDataException (422) si otro constraint

Bean Validation failure -> WebExchangeBindException -> 400
Validacion de negocio -> InvalidCustomerDataException -> 422
CustomerNotFoundException -> 404
LoanNotFoundException -> 404
OptimisticLockingFailureException -> 409 (VERSION_CONFLICT)
IllegalStateException (data integrity, config faltante) -> 500
Cualquier otro error -> 500
```

### ErrorCodes
- `VALIDATION_ERROR` - Bean Validation (400)
- `CUSTOMER_ALREADY_EXISTS` - Documento duplicado (409)
- `CUSTOMER_NOT_FOUND` - 404
- `LOAN_NOT_FOUND` - 404
- `INVOICE_NOT_FOUND` - 404
- `VERSION_CONFLICT` - Optimistic locking (409)
- `RESOURCE_CONFLICT` - Conflicto generico (409)
- `PRIMARY_PAYMENT_INSTRUMENT_REQUIRED` - 422
- `CARD_EXPIRED` - 422
- `ADDITIONAL_HOLDER_DOCUMENT_REQUIRED` - 422
- `INVALID_STATUS` - 422
- `INVOICE_GENERATION_FAILED` - Error NubeFact (500)
- `RATE_LIMIT_EXCEEDED` - 429
- `FORBIDDEN` - 403
- `UNEXPECTED_ERROR` - 500

### Estructura de ErrorResponse
```json
{
  "timestamp": "2024-01-01T00:00:00Z",
  "status": 400,
  "error": "Bad Request",
  "code": "VALIDATION_ERROR",
  "message": "Validation failed",
  "details": [{ "field": "personalInfo.firstName", "message": "must not be blank" }],
  "path": "/api/v1/customers",
  "correlationId": "uuid-here"
}
```

---

## CRIPTOGRAFIA

### Campos encriptados (AES-GCM 256-bit)
- `customer_documents.document_number_encrypted`
- `payment_cards.card_number_encrypted`
- `customer_financial_info.account_number_encrypted`
- `payment_instrument_holders.document_number_encrypted`

### Campos hasheados (HMAC-SHA256)
- `customer_documents.document_number_hash`
- `payment_cards.card_number_hash`
- `customer_financial_info.account_number_hash`
- `payment_instrument_holders.document_number_hash`

### Proceso de encriptacion
1. Genera IV aleatorio de 12 bytes
2. Encripta con AES/GCM/NoPadding (tag 128 bits)
3. Concatena IV + ciphertext, codifica en Base64

### Validacion de llaves (constructor Sha256CryptoService)
- AES key: exactamente 32 bytes
- HMAC key: minimo 32 bytes
- Si no cumplen, la app no levanta (IllegalArgumentException)

---

## PATRONES REACTIVOS IMPORTANTES

### Mono.defer() para lazy execution
```java
return Mono.defer(() -> {
    UUID id = UUID.randomUUID();  // se ejecuta en subscription-time
    Entity entity = mapper.toEntity(id, request, actor);
    return tx.transactional(...);
});
```

### concatMap dentro de transacciones (NO flatMap)
```java
Flux.fromIterable(items).concatMap(item -> repository.save(item))
```

### Mono.fromCallable() en vez de thenReturn()
```java
// MAL: thenReturn evalua en assembly-time
.thenReturn(buildResponse(entity))
// BIEN: fromCallable evalua en subscription-time
.then(Mono.fromCallable(() -> buildResponse(entity)))
```

### Mono.zip() para queries paralelas
```java
Mono.zip(repository.count(), repository.findList().collectList())
    .map(tuple -> new PageResponse(tuple.getT1(), tuple.getT2()))
```

### switchIfEmpty defensivo
```java
repository.findByCustomerId(id)
    .switchIfEmpty(Mono.error(new IllegalStateException("Not found: " + id)))
```

---

## CONSTANTES

### Status
- Customer: `ACTIVE`, `ARCHIVED`
- Loan: `ACTIVE`, `REVERSED`, `PAID` (el estado vencido de prestamo se elimino)
- Installment: `PENDING`, `PAID`, `PARTIAL`, `REVERSED` (el frontend aun tiene "En mora", pero el backend nunca lo envia)
- Invoice: `PENDING`, `ISSUED`, `ERROR`
- Refund: `INDEBIDO`, `DEVUELTO`
- Risk profile inicial: `PENDING_EVALUATION`

---

## ESTRUCTURA DE ARCHIVOS

```
src/main/java/com/creditoshorizonte/backend/
  BackendApplication.java
  config/
    R2dbcConfig.java              # ReactiveTransactionManager bean
    SecurityConfig.java           # OAuth2 JWT + CORS + roles extraction
    WebClientConfig.java          # Bean nubefactWebClient con baseUrl + token header
    NubefactProperties.java       # @ConfigurationProperties(prefix="app.nubefact")
  shared/
    aop/
      ControllerLoggingAspect.java  # AOP logging alrededor de controllers
    constants/
      ApiPaths.java               # /api/v1, paths de todos los modulos
      ErrorCodes.java             # Codigos de error
      HeaderConstants.java        # X-Correlation-ID
      PaymentInstrumentRole.java  # Enum: PRIMARY, ADDITIONAL
      RiskConstants.java          # PENDING_EVALUATION
      Roles.java                  # ADMIN, AGENT + expresiones SpEL HAS_ADMIN, HAS_ADMIN_OR_AGENT
      StatusConstants.java        # ACTIVE, ARCHIVED, REVERSED, PAID, etc.
    exception/
      *Exception.java             # CustomerAlreadyExistsException, CustomerNotFoundException, LoanNotFoundException, etc.
      ErrorResponse.java
      GlobalExceptionHandler.java
      mapper/ExceptionMapper.java
    ratelimit/
      RateLimitService.java
    repository/entity/
      BaseEntity.java             # id, createdAt/By/ByName, updatedAt/By/ByName, version, isNew()
    security/
      ActorProvider.java          # getCurrentActor(), getCurrentSub(), isCurrentUserAdmin()
    storage/
      R2Config.java               # Bean S3AsyncClient para R2
      R2Properties.java           # @ConfigurationProperties(prefix="app.r2")
      StorageService.java         # upload(), getPresignedUrl()
    util/
      CryptoService.java          # Interface: encrypt, decrypt, sha256Hex
      Sha256CryptoService.java    # Impl: AES-GCM + HMAC-SHA256
    web/
      CorrelationWebFilter.java   # X-Correlation-ID
      RateLimitWebFilter.java     # Rate limit por IP con Bucket4j
  customer/                       # CRUD completo de clientes
  loan/                           # Gestion de prestamos
  payment/                        # Procesamiento de pagos (separado de loan)
  refund/                         # Gestion de devoluciones
  simulator/                      # Simulador de prestamos
  agent/                          # Registros diarios de agentes
  balance/                        # Balance diario (caja, ingresos, gastos)
  cashbox/                        # Arqueo de caja (denominaciones)
  report/                         # Reportes (operaciones diarias, cartera)
  statusreport/                   # Reporte de estado mensual (solo ADMIN)
  kardex/                         # Kardex de prestamos
  system/                         # Configuracion del sistema (tasas, cargos, series)
  catalog/                        # Datos de catalogo (tipos de documento, bancos, etc.)
  tax/                            # Gestion de impuestos
```

---

## DEUDA TECNICA CONOCIDA

- **Tests del backend no compilan**: `CustomerControllerTest` usa `WebFluxTest`, que Spring Boot 4 movio de paquete; eso impide compilar todos los tests
- **Fecha del servidor**: `LoanService` y `LoanGenerateInvoiceUseCase` usan `LocalDate.now()` sin zona horaria. En Railway (UTC), entre las 19:00 y las 24:00 de Lima la fecha seria la del dia siguiente. Deberian usar `app.timezone` (Kardex y validador ya lo usan)
- **`Map.of` en `SystemCatalogRepository`**: lleno (10 entradas)
- **Frontend**: `useLoanConcepts` espera `monthlyInterestRate`, pero el backend devuelve `tcem`; errores de `tsc` previos en `map-api-to-form.ts`, `default-values.ts` y variables sin uso
- **Columna `customer_employment_info.ugel`**: texto antiguo que ya no se muestra
- **Lombok**: compilar con JDK 21 explicito; otros JDK pueden romperlo
