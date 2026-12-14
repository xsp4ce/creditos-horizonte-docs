# Base de Datos - Creditos Horizonte

Base de datos: **PostgreSQL 17** en **Railway**. La base local `horizonte` está vacía y no se usa.

| Base | Host público | Uso |
|---|---|---|
| Producción (desde 26/10/2026) | `trolley.proxy.rlwy.net` | La que usa el backend desplegado. Creada vacía: estructura de `DDL.txt` + `pg_trgm` e índice trigram (V009) + catálogos copiados de la base anterior |
| Anterior | `metro.proxy.rlwy.net` | Base de trabajo con los datos de prueba (clientes P0001…). Su `reference_types` quedó distinta de V018 (`code varchar(10)`, `timestamptz`, `created_by` NOT NULL); en producción sigue V018 |

**Datos iniciales de producción:** catálogos del formulario (32 filas en 10 tablas), ubigeo (25 departamentos, 196 provincias, 1843 distritos), `loan_rate_config` (TCEM 10%, mora 3%), `loan_charge_config` (4 cargos), `loan_code_sequences` P/R/I/D en 0 y `loan_invoice_series` FFF1=32, BBB1=1, INT1/F001/B001=0 (misma cuenta demo de Nubefact que la base anterior). Sin clientes, préstamos ni registros operativos.

`DDL.txt` está en orden alfabético y algunas FK apuntan a tablas posteriores: para crear una base desde cero hay que ordenar las tablas por dependencias (o crear primero las referenciadas).
Acceso: **R2DBC** (reactivo, no JDBC)

Fuente de verdad del schema: `docs/DDL.txt` (exportado directamente de la BD).

Sin Flyway/Liquibase (`spring.sql.init.mode: never`): los cambios de esquema se aplican a mano en Railway, **siempre antes** de desplegar el backend que los usa.

---

## TABLAS Y CAMPOS

> Todas las tablas tienen `created_by_name varchar(150)` y `updated_by_name varchar(150)` heredados de BaseEntity. Se omiten en las tablas de catálogo simples para brevedad pero están presentes en BD.

---

### customers

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | Generado en app |
| first_name | String | varchar(100) | NOT NULL | |
| last_name | String | varchar(150) | NOT NULL | |
| full_name | String | varchar(255) | NOT NULL | Concatenación firstName + " " + lastName |
| date_of_birth | LocalDate | date | NOT NULL | |
| email | String | varchar(150) | **nullable** | Sin NOT NULL en BD |
| cellphone_number | String | varchar(20) | nullable | |
| landline_number | String | varchar(20) | nullable | |
| status | String | varchar(30) | NOT NULL | default 'ACTIVE' |
| risk_profile | String | varchar(50) | NOT NULL | default 'PENDING_EVALUATION' |
| guarantor_id | UUID | uuid | nullable | FK → customers (el garante, otro cliente). CHECK: distinto de `id` (V017) |
| created_at | Instant | timestamp | NOT NULL | default now() |
| created_by | String | varchar(100) | nullable | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at | Instant | timestamp | nullable | |
| updated_by | String | varchar(100) | nullable | |
| updated_by_name | String | varchar(150) | nullable | |
| version | Long | bigint | NOT NULL | default 0, optimistic locking |

**Indexes:**
- trigram index en `full_name` (V009)
- `idx_customers_guarantor_id` en `guarantor_id` (V017)

---

### customer_documents

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| document_type_id | Long | bigint | NOT NULL | FK → document_types |
| document_number_encrypted | String | text | NOT NULL | AES-GCM, Base64 |
| document_number_hash | String | varchar(128) | NOT NULL | HMAC-SHA256 hex |
| verification_digit | String | varchar(10) | nullable | |
| issued_date | LocalDate | date | nullable | Obligatorio a nivel de aplicación |
| expiration_date | LocalDate | date | nullable | Obligatorio a nivel de aplicación |
| created_at/by/by_name | — | — | — | audit fields |
| updated_at/by/by_name | — | — | — | audit fields |
| version | Long | bigint | NOT NULL | default 0 |

**Indexes:**
- `UNIQUE(document_type_id, document_number_hash)`
- `idx_customer_documents_hash` en `document_number_hash`

---

### customer_addresses

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| department_id | Long | bigint | NOT NULL | FK → departments |
| province_id | Long | bigint | NOT NULL | FK → provinces |
| district_id | Long | bigint | NOT NULL | FK → districts |
| street_address | String | varchar(255) | NOT NULL | |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

---

### customer_employment_info

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| contract_type_id | Long | bigint | NOT NULL | FK → contract_types |
| workplace_type_id | Long | bigint | NOT NULL | FK → workplace_types |
| modular_number | String | varchar(50) | nullable | Código modular del colegio |
| nexus_code | String | varchar(50) | nullable | Código de plaza NEXUS (MINEDU). Renombrado desde `nepsus_code` (V019) |
| ugel | String | varchar(150) | nullable | Texto libre antiguo. Ningún tipo de trabajo lo muestra ya; se conserva por los datos de clientes antiguos (reemplazado por `ugel_type_id`) |
| education_institution_type_id | Long | bigint | nullable | FK → education_institution_types. Obligatorio para GER (V025) |
| ugel_type_id | Long | bigint | nullable | FK → ugel_types. Obligatorio para EDU (V026) |
| title_type_id | Long | bigint | nullable | FK → title_types. Obligatorio para EDU (V026) |
| personal_identification_code | String | varchar(50) | nullable | Código de Identificación Personal. Obligatorio para PNP y MIN (V028) |
| employment_detail | String | varchar(255) | nullable | Detalles. Obligatorio para tipos de trabajo sin campos específicos (V029) |
| company_name | String | varchar(255) | nullable | Obligatorio a nivel de aplicación |
| company_address | String | varchar(255) | nullable | Obligatorio a nivel de aplicación |
| company_reference_address | String | varchar(255) | nullable | Obligatorio a nivel de aplicación |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

**Campos por tipo de trabajo** (reglas por id, en `WorkplaceType` del backend y `WORKPLACE_TYPES` del frontend):

| Tipo (id, code) | Campos obligatorios |
|---|---|
| 1 GER | `modular_number`, `education_institution_type_id` (`nexus_code` opcional) |
| 2 EDU | `ugel_type_id`, `title_type_id`, `modular_number`, `nexus_code` (los dos códigos solo letras y números) |
| 4 PNP, 5 MIN | `personal_identification_code` (alfanumérico) |
| 6 GOB | `modular_number` |
| Cualquier tipo nuevo | `employment_detail` |

Al cambiar de tipo, los campos que dejan de aplicar **se conservan** (no se borran).

---

### customer_references

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| reference_type_id | Long | bigint | NOT NULL | FK → reference_types (V018) |
| full_name | String | varchar(200) | nullable | Solo para tipo Persona |
| phone_number | String | varchar(20) | nullable | Solo para tipo Persona |
| detail | String | varchar(100) | nullable | Solo para tipos distintos de Persona (V018) |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

---

### customer_legal_documents

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| notarial_letter_type_id | Long | bigint | nullable | FK → notarial_letter_types |
| notarial_registration_date | LocalDate | date | nullable | Obligatoria para PFR (fecha de registro) y RPP (fecha de ingreso) (V022) |
| notarial_expiration_date | LocalDate | date | nullable | Solo para tipo PFR. Se vació para RPP en V022 |
| power_letter_registration_number | String | varchar(100) | nullable | Si tiene valor, el cliente tiene carta poder. El banco es el de `customer_financial_info` (V023 eliminó `power_letter_bank_type_id`) |
| power_letter_revoked | boolean | boolean | not null, default false | Indica si la carta poder fue revocada. Solo aplica si hay `power_letter_registration_number`. Índice parcial `idx_customer_legal_documents_power_letter_revoked` para listar clientes con carta poder revocada (V024) |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

---

### customer_notes

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| note_text | String | text | NOT NULL | Sin límite de tamaño |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

---

### customer_financial_info

Banco, tipo de cuenta y número de cuenta del cliente, compartidos por la tarjeta principal y la adicional (V020, V021). Reemplaza a la tabla `payment_bank_accounts`, eliminada en V021.

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete), UNIQUE |
| bank_type_id | Long | bigint | NOT NULL | FK → bank_types |
| account_type_id | Long | bigint | NOT NULL | FK → account_types |
| account_number_encrypted | String | text | NOT NULL | AES-GCM, Base64 (V021) |
| account_number_hash | String | varchar(128) | NOT NULL | HMAC-SHA256 hex (V021) |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

**Indexes:** `idx_customer_financial_info_account_hash` en `account_number_hash`

---

### payment_instruments

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| customer_id | UUID | uuid | NOT NULL | FK → customers (cascade delete) |
| role | String | varchar(20) | NOT NULL | CHECK: 'PRIMARY' o 'ADDITIONAL' |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

---

### payment_cards

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| payment_instrument_id | UUID | uuid | NOT NULL | FK → payment_instruments (cascade delete) |
| card_number_encrypted | String | text | NOT NULL | AES-GCM, Base64 |
| card_number_hash | String | varchar(128) | NOT NULL | HMAC-SHA256 hex |
| expiration_month | Integer | integer | NOT NULL | CHECK: 1-12 |
| expiration_year | Integer | integer | NOT NULL | |
| cardholder_name | String | varchar(200) | NOT NULL | |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

**Indexes:** `idx_payment_cards_hash` en `card_number_hash`

---

### payment_instrument_holders

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| payment_instrument_id | UUID | uuid | NOT NULL | FK → payment_instruments (cascade delete) |
| document_type_id | Long | bigint | NOT NULL | FK → document_types |
| document_number_encrypted | String | text | NOT NULL | AES-GCM, Base64 |
| document_number_hash | String | varchar(128) | NOT NULL | HMAC-SHA256 hex |
| audit fields | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

**Indexes:** `idx_pi_holders_hash` en `document_number_hash`

---

### loans

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | default gen_random_uuid() |
| customer_id | UUID | uuid | NOT NULL | FK → customers |
| code | String | varchar(10) | nullable | UNIQUE. Generado desde loan_code_sequences (prefix 'P') |
| amount | BigDecimal | numeric(12,2) | NOT NULL | Monto del préstamo |
| term | int | integer | NOT NULL | Número de cuotas |
| start_date | LocalDate | date | NOT NULL | |
| tcem | BigDecimal | numeric(10,6) | NOT NULL | Tasa mensual elegida para el préstamo (editable al crear; si no se envía, la TCEM activa de Sistema) |
| penalty_rate | BigDecimal | numeric(10,4) | NOT NULL | Tasa de mora (snapshot de loan_rate_config al crear) |
| monthly_payment | BigDecimal | numeric(12,2) | NOT NULL | Cuota fija mensual |
| total_payment | BigDecimal | numeric(12,2) | NOT NULL | Suma total de pagos |
| total_interest | BigDecimal | numeric(12,2) | NOT NULL | Suma total de intereses |
| outstanding_balance | BigDecimal | numeric | NOT NULL | default 0. Capital pendiente |
| status | String | varchar(20) | NOT NULL | default 'ACTIVE'. Valores: ACTIVE, ON_HOLD (stand by), PAID, REVERSED, RENEWED (cerrado por una renovación) |
| credit_balance | BigDecimal | numeric(12,2) | NOT NULL | (V039) Saldo a favor: lo que sobró de pagos que no cubrieron la cuota, después de mora e interés. Default 0 |
| on_hold_since | LocalDate | date | nullable | (V039) Fecha del pago que dejó el préstamo en stand by. Mientras está ON_HOLD, interés y mora se calculan a esta fecha (congelados) |
| renewed_from_loan_id | UUID | uuid | nullable | (V040) FK → loans. Préstamo anterior que este préstamo renovó |
| cash_disbursed | BigDecimal | numeric(12,2) | NOT NULL | (V040) Efectivo realmente entregado al cliente. = amount en un préstamo normal; en una renovación = max(préstamo nuevo − deuda a cerrar, 0). Balance y Balance General suman esta columna como "vales" |
| reversed_at | Instant | timestamp with time zone | nullable | (V041) Fecha y hora del extorno. Se llena al extornar; el reporte de extornos filtra por esta fecha en hora de Lima |
| reversed_by | String | varchar(255) | nullable | (V041) Usuario que hizo el extorno |
| vale_pdf_key | String | varchar(500) | nullable | Clave S3/R2 del PDF del vale |
| observations | String | varchar(500) | nullable | (V032) Observaciones del vale. Editables; al editarlas se regenera el PDF |
| created_at | Instant | timestamp with time zone | nullable | default now() |
| created_by | String | varchar(255) | nullable | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at | Instant | timestamp with time zone | nullable | |
| updated_by | String | varchar(255) | nullable | |
| updated_by_name | String | varchar(150) | nullable | |
| version | Long | bigint | nullable | default 0 |

**Status transitions:** ACTIVE → PAID (outstanding_balance ≤ 0) | ACTIVE → REVERSED (sin pagos). No existe estado vencido de préstamo: solo las cuotas generan mora.

**Nota importante:** El campo `annual_interest_rate` fue eliminado en V005. La tasa por defecto vive en `loan_rate_config`; `tcem` y `penalty_rate` del préstamo quedan fijados al crearlo y no cambian si después se modifican en Sistema.

---

### loan_rate_config

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| code | String | varchar(50) | NOT NULL | Identificador de la tasa (ej: 'TCEA', 'INTERES_MORATORIO') |
| rate | BigDecimal | numeric(10,6) | NOT NULL | Valor de la tasa |
| active | boolean | boolean | NOT NULL | default true |
| created_at | Instant | timestamp with time zone | NOT NULL | |
| created_by | String | varchar(255) | NOT NULL | |
| created_by_name | String | varchar(255) | nullable | |
| updated_at | Instant | timestamp with time zone | nullable | |
| updated_by | String | varchar(255) | nullable | |
| updated_by_name | String | varchar(255) | nullable | |
| version | Long | bigint | nullable | |

**Constraint:** `UNIQUE(code, active)` — permite tener histórico de tasas por código.

**Regla de negocio:** Puede existir múltiples filas por código, pero solo una con `active=true` por código.

---

### loan_charge_config

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| name | String | varchar(100) | NOT NULL | Nombre del cargo |
| rate | BigDecimal | numeric(10,6) | NOT NULL | Porcentaje sobre monto del préstamo |
| display_order | int | integer | NOT NULL | Orden de visualización |
| active | boolean | boolean | NOT NULL | default true |
| created_at | Instant | timestamp with time zone | NOT NULL | |
| created_by | String | varchar(255) | NOT NULL | |
| created_by_name | String | varchar(255) | nullable | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | |

**Cargos configurados:** Interés Compensatorio (6.5041% + IGV), Infocorp, Recaudo y Cobertura. Sumados dan exactamente la TCEM por defecto (10%). Los cargos se escalan al **interés total del cronograma** con `totalInterest / (amount * tcemPorDefecto)`, así el desglose y el comprobante suman exactamente el interés de todas las cuotas; el último cargo absorbe la diferencia de redondeo (ej.: S/ 1,000 al 8% en 1 cuota → 61.40 + 7.44 + 3.72 + 7.44 = 80.00; S/ 1,000 al 10% en 2 cuotas → total 152.38, 15.24%). Antes del 26/10/2026 se escalaban con `tcem / tcemPorDefecto` (interés de un solo mes) sin importar el plazo; los préstamos creados antes conservan ese desglose en `loan_cost_items`. No son un cobro aparte: son el desglose del interés.

---

### loan_code_sequences

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| prefix | String | char(1) | PK | 'P' préstamos, 'R' pagos (recibos), 'I' excedentes indebidos, 'D' devoluciones |
| last_number | int | integer | NOT NULL | default 0, se incrementa atómicamente |

**Uso:** Genera códigos tipo `P0001`, `R0042`, `I0003`, `D0007`. El incremento debe hacerse con `DatabaseClient` directo (`UPDATE ... RETURNING last_number`), no con `@Modifying`.

**Insertar antes de usar:**
```sql
INSERT INTO loan_code_sequences (prefix, last_number) VALUES ('P', 0), ('R', 0), ('I', 0), ('D', 0);
```

---

### loan_installments

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | default gen_random_uuid() |
| loan_id | UUID | uuid | NOT NULL | FK → loans |
| number | int | integer | NOT NULL | Número de cuota (1..term) |
| due_date | LocalDate | date | NOT NULL | |
| planned_payment | BigDecimal | numeric(12,2) | NOT NULL | Cuota fija tabla francesa |
| planned_principal | BigDecimal | numeric(12,2) | NOT NULL | |
| planned_interest | BigDecimal | numeric(12,2) | NOT NULL | |
| planned_balance | BigDecimal | numeric(12,2) | NOT NULL | Saldo después de cuota |
| status | String | varchar(20) | NOT NULL | default 'PENDING'. Valores: PENDING, PARTIAL (pagos anteriores a V039), PAID, ON_HOLD (stand by), REVERSED |
| paid_amount | BigDecimal | numeric(12,2) | nullable | |
| paid_date | LocalDate | date | nullable | |
| discount | BigDecimal | numeric(15,2) | NOT NULL | default 0. Condonación aplicada |
| paid_penalty | BigDecimal | numeric | nullable | Mora pagada acumulada |
| paid_interest | BigDecimal | numeric | nullable | Interés pagado acumulado |
| paid_principal | BigDecimal | numeric | nullable | Capital pagado acumulado |
| created_at/by/by_name | — | — | — | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | default 0 |

**Descuento:** reduce `amountDue` (payment + penalty - discount, min 0) pero NO afecta `outstanding_balance` del préstamo. Máximo = `planned_payment`. Solo modificable si status ≠ PAID.

---

### loan_cost_items

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | default gen_random_uuid() |
| loan_id | UUID | uuid | NOT NULL | FK → loans |
| name | String | varchar(100) | NOT NULL | Ej: "Interés Compensatorio" |
| rate | BigDecimal | numeric(6,3) | NOT NULL | Porcentaje |
| base | BigDecimal | numeric(12,2) | NOT NULL | rate × amount (o totalInterest para compensatorio) |
| igv | BigDecimal | numeric(12,2) | NOT NULL | base × 0.18 |
| total | BigDecimal | numeric(12,2) | NOT NULL | base + igv |
| display_order | int | integer | NOT NULL | |
| created_at/by/by_name | — | — | — | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | default 0 |

**Nota:** Snapshot estático del desglose de costos al momento de crear el préstamo.

---

### loan_payments

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| loan_id | UUID | uuid | NOT NULL | FK → loans |
| code | String | varchar(10) | nullable | UNIQUE. Generado desde loan_code_sequences (prefix 'R') |
| amount | BigDecimal | numeric | NOT NULL | Monto total ingresado |
| paid_date | LocalDate | date | NOT NULL | |
| payment_method | String | varchar(10) | NOT NULL | (V038) Medio de pago: 'CASH' (efectivo) o 'BANK' (banco). Default 'CASH'. Balance y Balance General suman como cobranza solo los CASH; los BANK solo aparecen en reportes |
| total_applied | BigDecimal | numeric | NOT NULL | Monto efectivamente aplicado a cuotas |
| surplus | BigDecimal | numeric | NOT NULL | Excedente (amount - total_applied - credit_amount) |
| credit_amount | BigDecimal | numeric(12,2) | NOT NULL | (V039) Parte del pago que pasó a saldo a favor del préstamo (pago que no cubrió la cuota). Default 0. Cuenta como cobranza (entró dinero), pero no se aplica a cuotas |
| recibo_pdf_key | String | varchar(500) | nullable | Clave S3/R2 del PDF del recibo |
| observations | String | varchar(500) | nullable | (V032) Observaciones del recibo. Editables; al editarlas se regenera el PDF |
| created_at | Instant | timestamp with time zone | NOT NULL | |
| created_by | String | varchar | NOT NULL | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | |

---

### loan_payment_details

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| payment_id | UUID | uuid | NOT NULL | FK → loan_payments |
| installment_number | int | integer | NOT NULL | Número de cuota afectada |
| penalty_applied | BigDecimal | numeric | NOT NULL | |
| interest_applied | BigDecimal | numeric | NOT NULL | |
| principal_applied | BigDecimal | numeric | NOT NULL | |
| created_at | Instant | timestamp with time zone | NOT NULL | |
| created_by | String | varchar | NOT NULL | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | |

---

### loan_refunds

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | default gen_random_uuid() |
| payment_id | UUID | uuid | NOT NULL | FK → loan_payments |
| code | String | varchar(10) | NOT NULL | UNIQUE. Al crearse (excedente) prefix 'I'; al marcarse DEVUELTO se reemplaza por uno con prefix 'D' |
| status | String | varchar(20) | NOT NULL | default 'INDEBIDO' |
| devolucion_pdf_key | String | varchar(500) | nullable | Clave S3/R2 del PDF de devolución |
| observations | String | varchar(500) | nullable | (V032) Observaciones de la devolución. Se ingresan al marcar devuelto y son editables; en una devolución INDEBIDO no se regenera PDF (no existe) |
| refunded_at | Instant | timestamptz | nullable | (V035) Momento en que se marcó DEVUELTO. No cambia al editar observaciones. Lo usa el Balance General para sumar devoluciones del día (hora de Lima) |
| refunded_by | String | varchar(100) | nullable | (V036) Usuario que marcó DEVUELTO. No cambia al editar observaciones. Lo usa el balance del agente para sumar sus devoluciones del día |
| created_at | Instant | timestamp with time zone | NOT NULL | default now() |
| created_by | String | varchar(150) | NOT NULL | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at/by/by_name | — | — | — | |
| version | int | integer | NOT NULL | default 1 |

**Indexes:** `idx_loan_refunds_payment_id`, `idx_loan_refunds_status`, `idx_loan_refunds_refunded_at` (V035), `idx_loan_refunds_refunded_by` (V036)

---

### loan_invoice_series

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| serie | String | varchar(4) | PK | Ej: "FFF1", "BBB1", "INT1" |
| tipo_comprobante | int | integer | NOT NULL | 0=Interno, 1=Factura, 2=Boleta |
| ultimo_numero | int | integer | NOT NULL | default 0, contador atómico |

**IMPORTANTE:** Las series de Nubefact deben coincidir con `NUBEFACT_SERIE_BOLETA` y `NUBEFACT_SERIE_FACTURA`. Los comprobantes internos usan la serie propia `INT1` (`InvoiceSeriesService.INTERNAL_SERIE`), que no consume números de Nubefact (V031; V030 alineó FFF1 y creó BBB1). El incremento atómico se hace con `DatabaseClient` directo (`UPDATE ... RETURNING ultimo_numero`), **NO** con `@Modifying`.

**Estado al 20/10/2026:**

| serie | tipo_comprobante | Uso | ultimo_numero |
|---|---|---|---|
| FFF1 | 1 | Factura, cuenta de pruebas de Nubefact | 32 |
| BBB1 | 2 | Boleta, cuenta de pruebas de Nubefact | 1 |
| INT1 | 0 | Comprobantes internos | 3 |
| F001 / B001 | — | Reservadas para producción, sin usar | 0 |

**Contador atrasado:** si Nubefact responde `"Este documento ya existe en NubeFacT", codigo 23`, el `ultimo_numero` de la BD está por detrás de los números ya usados en la cuenta. Alinearlo al último usado y reintentar el comprobante (`POST /loans/{id}/invoice/retry`). La numeración en Nubefact puede tener huecos.

---

### loan_invoices

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| loan_id | UUID | uuid | NOT NULL | FK → loans |
| serie | String | varchar(4) | NOT NULL | |
| numero | int | integer | NOT NULL | Correlativo |
| tipo_comprobante | int | integer | NOT NULL | 0=Interno, 1=Factura, 2=Boleta |
| document_type | String | varchar(20) | NOT NULL | default 'NUBEFACT'. 'INTERNO' usa la serie INT1 |
| status | String | varchar(20) | NOT NULL | default 'PENDING' |
| nubefact_enlace | String | text | nullable | |
| enlace_pdf | String | text | nullable | |
| enlace_xml | String | text | nullable | |
| enlace_cdr | String | text | nullable | |
| aceptada_por_sunat | Boolean | boolean | nullable | |
| sunat_description | String | text | nullable | |
| total_gravada | BigDecimal | numeric(14,2) | nullable | |
| total_igv | BigDecimal | numeric(14,2) | nullable | |
| total | BigDecimal | numeric(14,2) | nullable | |
| error_message | String | text | nullable | Solo si status=ERROR |
| created_at | Instant | timestamp with time zone | NOT NULL | |
| created_by | String | varchar(255) | NOT NULL | |
| created_by_name | String | varchar(150) | nullable | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | nullable | |

**Indexes:** `UNIQUE(serie, numero)`

---

### agent_daily_records

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| date | LocalDate | date | NOT NULL | |
| charge | BigDecimal | numeric(12,2) | NOT NULL | default 0. Cobros realizados |
| commission | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| deposits | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| collections | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| other | BigDecimal | numeric(12,2) | NOT NULL | default 0. Otros ingresos |
| total_income | BigDecimal | numeric(12,2) | NOT NULL | Suma de ingresos |
| withdrawals | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| itf | BigDecimal | numeric(12,2) | NOT NULL | default 0. Impuesto a transacciones financieras |
| surplus | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| credit | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| total_expenses | BigDecimal | numeric(12,2) | NOT NULL | Suma de gastos |
| balance | BigDecimal | numeric(12,2) | NOT NULL | total_income - total_expenses |
| bank_balance | BigDecimal | numeric(12,2) | NULL | Saldo bancario; base del cálculo del ITF. Registros anteriores a V033 en NULL |
| created_at/by/by_name | — | timestamptz (at) | — | `created_by` = agente dueño |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Constraints:** `uq_agent_daily_records_created_by_date` UNIQUE(created_by, date)
**Indexes:** `idx_agent_daily_records_created_by_date`

---

### balance_daily_records

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| date | LocalDate | date | NOT NULL | |
| previous_cash | BigDecimal | numeric(12,2) | NOT NULL | default 0. Efectivo del día anterior |
| cash_delivered | BigDecimal | numeric(12,2) | NOT NULL | default 0. Dinero entregado al agente |
| collections | BigDecimal | numeric(12,2) | NOT NULL | default 0. Total cobrado |
| agent_credit | BigDecimal | numeric(12,2) | NOT NULL | default 0. Abono del agente |
| agent_charge | BigDecimal | numeric(12,2) | NOT NULL | default 0. Cargo al agente |
| vouchers | BigDecimal | numeric(12,2) | NOT NULL | default 0. Desembolsos (préstamos) |
| refunds | BigDecimal | numeric(12,2) | NOT NULL | default 0. Devoluciones pagadas |
| cash_on_hand | BigDecimal | numeric(12,2) | NOT NULL | default 0. Efectivo resultante |
| created_at/by/by_name | — | — | — | `created_by` = agente dueño |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Constraints:** ninguno además de la PK (el UNIQUE sobre agent_sub se eliminó con la columna en V016).

**Cálculo (balance del agente):** al crear y con `POST /api/v1/balances/{id}/recalculate`, filtrando por el `created_by` del balance (el agente dueño):
- `previous_cash` = `cash_on_hand` del balance del mismo agente con fecha − 1; si no existe, 0.
- `cash_delivered` = manual (es lo único que se edita con `PUT`).
- `collections` = suma de `loan_payments.amount` con código `R%`, `paid_date` = fecha y `created_by` = agente.
- `vouchers` = suma de `loans.amount` con `start_date` = fecha, `status <> 'REVERSED'` y `created_by` = agente.
- `refunds` = suma de `loan_payments.surplus` de las `loan_refunds` DEVUELTO con `refunded_by` = agente y `refunded_at` (hora de Lima) en la fecha.
- `agent_credit` / `agent_charge` = abono y cargo del registro de Agentes del mismo agente y fecha.
- Recalcular no actualiza los días siguientes.

---

### balance_income_lines

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| balance_id | UUID | uuid | NOT NULL | FK → balance_daily_records (cascade delete) |
| category | String | varchar(50) | NOT NULL | Categoría del ingreso |
| description | String | varchar(200) | nullable | |
| amount | BigDecimal | numeric(12,2) | NOT NULL | |
| display_order | int | integer | NOT NULL | default 1 |
| created_at/by/by_name | — | — | — | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Indexes:** `idx_balance_income_lines_balance_id`

---

### balance_expense_lines

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| balance_id | UUID | uuid | NOT NULL | FK → balance_daily_records (cascade delete) |
| description | String | varchar(200) | NOT NULL | |
| amount | BigDecimal | numeric(12,2) | NOT NULL | |
| display_order | int | integer | NOT NULL | default 1 |
| created_at/by/by_name | — | — | — | |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Indexes:** `idx_balance_expense_lines_balance_id`

---

### general_balance_daily_records

(V034) Balance General del administrador. Mismos campos que `balance_daily_records`; un solo registro por fecha (se asume un único usuario ADMIN). Aplicada en metro el 15/11/2026 y en producción el 13/12/2026.

Se genera automáticamente para la fecha elegida (y se puede **Recalcular**; no hay edición manual de montos):
- `cash_delivered` = suma de `agent_daily_records.withdrawals` de todos los agentes con esa fecha.
- `collections` = suma de `loan_payments.amount` con `paid_date` = fecha y código `R%`.
- `vouchers` = suma de `loans.amount` con `start_date` = fecha y `status <> 'REVERSED'`.
- `refunds` = suma de `loan_payments.surplus` de las `loan_refunds` DEVUELTO cuyo `refunded_at` (hora de Lima) cae en la fecha.
- `agent_credit` / `agent_charge` = 0. Las líneas manuales de ingresos/egresos se mantienen.

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| date | LocalDate | date | NOT NULL | |
| previous_cash | BigDecimal | numeric(12,2) | NOT NULL | default 0. `cash_on_hand` del Balance General del día anterior (fecha − 1); si no existe, 0 |
| cash_delivered | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| collections | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| agent_credit | BigDecimal | numeric(12,2) | NOT NULL | default 0. Por ahora siempre 0 |
| agent_charge | BigDecimal | numeric(12,2) | NOT NULL | default 0. Por ahora siempre 0 |
| vouchers | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| refunds | BigDecimal | numeric(12,2) | NOT NULL | default 0 |
| cash_on_hand | BigDecimal | numeric(12,2) | NOT NULL | default 0. Efectivo resultante |
| created_at/by/by_name | — | timestamptz / varchar | — | |
| updated_at/by/by_name | — | timestamptz / varchar | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Constraints:** `uq_general_balance_daily_records_date UNIQUE(date)`

---

### general_balance_income_lines

(V034) Igual que `balance_income_lines`.

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| balance_id | UUID | uuid | NOT NULL | FK → general_balance_daily_records (cascade delete) |
| category | String | varchar(50) | NOT NULL | |
| description | String | varchar(200) | nullable | |
| amount | BigDecimal | numeric(12,2) | NOT NULL | |
| display_order | int | integer | NOT NULL | default 1 |
| created_at/by/by_name | — | timestamptz / varchar | — | |
| updated_at/by/by_name | — | timestamptz / varchar | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Indexes:** `idx_general_balance_income_lines_balance_id`

---

### general_balance_expense_lines

(V034) Igual que `balance_expense_lines`.

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| balance_id | UUID | uuid | NOT NULL | FK → general_balance_daily_records (cascade delete) |
| description | String | varchar(200) | NOT NULL | |
| amount | BigDecimal | numeric(12,2) | NOT NULL | |
| display_order | int | integer | NOT NULL | default 1 |
| created_at/by/by_name | — | timestamptz / varchar | — | |
| updated_at/by/by_name | — | timestamptz / varchar | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Indexes:** `idx_general_balance_expense_lines_balance_id`

---

### cash_box

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | (constraint heredada: `cash_box_entries_pkey`) |
| date | LocalDate | date | NOT NULL | |
| qty_200 | int | integer | NOT NULL | default 0 |
| qty_100 | int | integer | NOT NULL | default 0 |
| qty_50 | int | integer | NOT NULL | default 0 |
| qty_20 | int | integer | NOT NULL | default 0 |
| qty_10 | int | integer | NOT NULL | default 0 |
| qty_5 | int | integer | NOT NULL | default 0 |
| qty_2 | int | integer | NOT NULL | default 0 |
| qty_1 | int | integer | NOT NULL | default 0 |
| qty_050 | int | integer | NOT NULL | default 0. Monedas S/0.50 |
| qty_020 | int | integer | NOT NULL | default 0. Monedas S/0.20 |
| qty_010 | int | integer | NOT NULL | default 0. Monedas S/0.10 |
| total | BigDecimal | numeric(12,2) | NOT NULL | Total calculado |
| created_at/by/by_name | — | timestamptz (at) | — | `created_by_name` = claim `https://www.creditoshorizonte.com/name` del token |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 1 |

**Constraints:** `uq_cash_box_created_by_date` UNIQUE(created_by, date)
**Indexes:** `idx_cash_box_created_by_date`

**Cuadre:** al crear o editar, el `total` debe ser igual al `balance` del registro de `agent_daily_records` del dueño en esa fecha. Si no existe ese registro o el `balance_daily_records` del dueño en esa fecha → 409 `Primero registra Agentes y Balance de esta fecha`. Si no coincide → no se guarda, 409 `La caja no coincide` y se crea una `notifications` `CASH_BOX_MISMATCH` para ADMIN. Toda caja guardada coincide; la respuesta no expone el saldo esperado. `GET /api/v1/cash-boxes/readiness?date=` dice si el usuario ya puede guardar caja ese día.

---

### notifications

(V037) Notificaciones consolidadas por destinatario.

| Campo | Tipo Java | Tipo BD | Nullable | Notas |
|---|---|---|---|---|
| id | UUID | uuid | PK | |
| type | String | varchar(50) | NOT NULL | `CASH_BOX_MISMATCH` |
| recipient_role | String | varchar(20) | nullable | `ADMIN` / `AGENT`: la ven todos los usuarios con ese rol |
| recipient_sub | String | varchar(100) | nullable | Destinatario puntual. CHECK: role o sub no nulos |
| reference_date | LocalDate | date | nullable | Fecha de la caja |
| amount | BigDecimal | numeric(12,2) | nullable | Monto que se quiso guardar |
| expected_amount | BigDecimal | numeric(12,2) | nullable | Monto que debería ser |
| details | String | text | nullable | JSON con las cantidades por denominación (`qty200`…`qty010`) |
| read_at | Instant | timestamptz | nullable | Leída (una sola marca para todos los destinatarios del rol: se asume un admin) |
| read_by | String | varchar(100) | nullable | |
| created_at/by/by_name | — | — | — | `created_by` / `created_by_name` = agente de la caja |
| updated_at/by/by_name | — | — | — | |
| version | Long | bigint | NOT NULL | default 0 |

**Indexes:** `idx_notifications_recipient_role (recipient_role, created_at DESC)`, `idx_notifications_recipient_sub (recipient_sub, created_at DESC)`
**API:** `GET /api/v1/notifications` (últimas 100), `GET /unread-count`, `POST /{id}/read`, `POST /read-all`. Tópico de tiempo real `notifications`.

---

## TABLAS DE CATÁLOGO

Todas siguen la misma estructura base:

```
id          bigserial PK
code        varchar(20) UNIQUE NOT NULL
description varchar(100) NOT NULL
active      boolean default true NOT NULL
created_at  timestamp default now() NOT NULL
created_by  varchar(100)
updated_at  timestamp
updated_by  varchar(100)
version     bigint default 0 NOT NULL
```

### document_types

| id | code | description | Largo del número | Código NubeFact/SUNAT | Tipo comprobante |
|---|---|---|---|---|---|
| 1 | DNI | Documento Nacional de Identidad | 8 dígitos (+ dígito verificador obligatorio) | "1" | Boleta (serieBoleta) |
| 2 | RUC | Registro Único de Contribuyentes | 11 dígitos | "6" | Factura (serieFactura) |
| 3 | PAS | Pasaporte | 9 dígitos | — | — |
| 4 | CEX | Carnet de Extranjería | 9 dígitos | — | — |

**CRÍTICO:**
- El backend usa `documentTypeId == 2L` para detectar RUC y emitir factura.
- Los ids y largos están fijados en el enum `DocumentType.java`; no cambiarlos en BD sin actualizar el enum.

### bank_types
Bancos disponibles para `customer_financial_info`.

### account_types
Tipos de cuenta bancaria para `customer_financial_info`.

### contract_types
Tipos de contrato laboral para `customer_employment_info`.

### workplace_types
Tipos de lugar de trabajo para `customer_employment_info`.

| id | code | description |
|---|---|---|
| 1 | GER | Gerencia Regional de Educación |
| 2 | EDU | Educación |
| 4 | PNP | Policía Nacional del Perú |
| 5 | MIN | MINSA |
| 6 | GOB | Gobierno Regional |

El tipo 1 se renombró en V025. El tipo 3 `ADM` (Administrativos) se eliminó en V027; su único cliente pasó a `GOB`. Los campos de cada tipo están en `customer_employment_info`. Un tipo nuevo creado en Sistema exige `employment_detail`.

**CRÍTICO:** las reglas se definen por id (enum `WorkplaceType.java`); no cambiar los ids en BD sin actualizar el enum.

### education_institution_types
Tipo de institución para el tipo de trabajo GER (`customer_employment_info.education_institution_type_id`, V025). Editable en Sistema (`/catalogs/education-institution-types`).

| code | description |
|---|---|
| INS | Instituto |
| GRELL | GRELL |

### ugel_types
UGEL para el tipo de trabajo EDU (`customer_employment_info.ugel_type_id`, V026). Editable en Sistema (`/catalogs/ugel-types`).

| code | description |
|---|---|
| UGEL1 | UGEL 1 |
| UGEL2 | UGEL 2 |
| UGEL3 | UGEL 3 |
| UGEL4 | UGEL 4 |

### title_types
Título para el tipo de trabajo EDU (`customer_employment_info.title_type_id`, V026). Editable en Sistema (`/catalogs/title-types`).

| code | description |
|---|---|
| ADM | Administrativo |
| DOC | Docente |

**Límite:** `SystemCatalogRepository` mapea los catálogos con `Map.of`, que admite hasta 10 entradas y ya tiene 10. El próximo catálogo exige cambiarlo a `Map.ofEntries`.

### notarial_letter_types
Tipos de carta notarial para `customer_legal_documents`.

| id | code | description | Fechas |
|---|---|---|---|
| 1 | PFR | Poder fuera de registro | `notarial_registration_date` y `notarial_expiration_date` obligatorias |
| 2 | RPP | RR. PP. | Sin fechas |

**CRÍTICO:** los ids están fijados en el enum `NotarialLetterType.java`; no cambiarlos en BD sin actualizar el enum.

### reference_types
Tipos de referencia para `customer_references` (V018).

| id | code | description | Campos que aplican |
|---|---|---|---|
| 1 | PER | Persona | `full_name`, `phone_number` |
| 2 | PUB | Publicidad | `detail` |
| 3 | RED | Red social | `detail` |

**CRÍTICO:** el backend identifica al tipo Persona por `id = 1` (`CreateCustomerRequest.CustomerReference.PERSON_TYPE_ID`). No desactivar ni cambiar ese registro.

---

## TABLAS GEOGRÁFICAS

### departments
```
id    bigserial PK
name  varchar(20) UNIQUE NOT NULL
+ audit fields
```

### provinces
```
id             bigserial PK
department_id  bigint NOT NULL FK → departments
name           varchar(100) UNIQUE NOT NULL
+ audit fields
```

### districts
```
id           bigserial PK
province_id  bigint NOT NULL FK → provinces
name         varchar(100) NOT NULL
+ audit fields
```

---

## RELACIONES

```
customers (1)
  |-- customer_documents (1)            [document_type_id → document_types]
  |-- customer_addresses (1)            [department_id → departments, province_id → provinces, district_id → districts]
  |-- customer_employment_info (1)      [contract_type_id → contract_types, workplace_type_id → workplace_types,
  |                                      education_institution_type_id → education_institution_types,
  |                                      ugel_type_id → ugel_types, title_type_id → title_types]
  |-- guarantor_id → customers.id (otro customer, opcional)
  |-- customer_references (N, mínimo 1)  [reference_type_id → reference_types]
  |-- customer_legal_documents (1)      [notarial_letter_type_id → notarial_letter_types]
  |-- customer_notes (N)
  |-- customer_financial_info (1)       [bank_type_id → bank_types, account_type_id → account_types, número de cuenta]
  |-- payment_instruments (2: 1 PRIMARY + 1 ADDITIONAL)
  |     |-- payment_cards (1)
  |     |-- payment_instrument_holders (0..1)     [document_type_id → document_types, solo si role=ADDITIONAL]
  |-- loans (N)
        |-- loan_installments (N, 1 por cuota)
        |-- loan_cost_items (N, snapshot de cargos al crear)
        |-- loan_payments (N)
        |     |-- loan_payment_details (N, 1 por cuota afectada)
        |     |-- loan_refunds (0..1, si hubo surplus devuelto)
        |-- loan_invoices (1, comprobante NubeFact o interno)

loan_rate_config (standalone, múltiples por code, 1 active=true por code)
loan_charge_config (standalone, N activos)
loan_invoice_series (standalone, contadores por serie)
loan_code_sequences (standalone, contadores por prefix)

agent_daily_records (standalone por created_by + date)
balance_daily_records (standalone por created_by + date)
  |-- balance_income_lines (N, cascade delete)
  |-- balance_expense_lines (N, cascade delete)
cash_box (standalone por created_by + date)
```

---

## CONSTRAINTS CONOCIDOS

| Constraint | Tabla | Tipo | Columnas |
|---|---|---|---|
| `customer_documents_document_type_id_document_number_hash_key` | customer_documents | UNIQUE | (document_type_id, document_number_hash) |
| `fk_customers_guarantor` | customers | FK | guarantor_id → customers(id) |
| `chk_customers_guarantor_not_self` | customers | CHECK | guarantor_id <> id |
| `fk_customer_references_reference_type` | customer_references | FK | reference_type_id → reference_types(id) |
| `UNIQUE(customer_id)` | customer_financial_info | UNIQUE | (customer_id) |
| `loan_rate_config_code_active_unique` | loan_rate_config | UNIQUE | (code, active) |
| `UNIQUE(serie, numero)` | loan_invoices | UNIQUE | (serie, numero) |
| `uq_agent_daily_records_created_by_date` | agent_daily_records | UNIQUE | (created_by, date) |
| `uq_cash_box_created_by_date` | cash_box | UNIQUE | (created_by, date) |

Cuando se agreguen más constraints, registrar en `ConstraintConstants.java` y agregar un `if` en `ExceptionMapper.mapDataIntegrityError()`.

---

## QUERIES CUSTOM

### CustomerQueries.java

#### LIST_CUSTOMERS
```sql
SELECT c.id, c.first_name, c.last_name, cd.document_number_encrypted,
    c.cellphone_number, cei.ugel, cld.notarial_expiration_date
FROM customers c
LEFT JOIN customer_documents cd ON cd.customer_id = c.id
LEFT JOIN customer_employment_info cei ON cei.customer_id = c.id
LEFT JOIN customer_legal_documents cld ON cld.customer_id = c.id
WHERE c.status = :status
ORDER BY c.created_at DESC
LIMIT :limit OFFSET :offset
```

#### COUNT_CUSTOMERS
```sql
SELECT COUNT(*) FROM customers WHERE status = :status
```

#### SEARCH_CUSTOMERS
```sql
SELECT c.id, c.full_name, cd.document_number_encrypted
FROM customers c
LEFT JOIN customer_documents cd ON cd.customer_id = c.id
WHERE c.full_name ILIKE :nameQuery OR cd.document_number_hash = :docHash
LIMIT :limit
```

### LoanQueries.java

#### LIST_LOANS
```sql
SELECT l.id, l.customer_id, c.full_name AS customer_full_name,
    cd.document_number_encrypted, l.amount, l.term, l.monthly_payment,
    l.start_date, l.status, l.created_at, l.code
FROM loans l
JOIN customers c ON c.id = l.customer_id
LEFT JOIN customer_documents cd ON cd.customer_id = c.id
WHERE l.status = :status
ORDER BY l.created_at DESC
LIMIT :limit OFFSET :offset
```

#### LIST_SURPLUS_PAYMENTS
```sql
SELECT lp.id, lp.loan_id, lp.code, c.full_name AS customer_full_name,
    cd.document_number_encrypted, lp.amount, lp.paid_date,
    lp.surplus, lp.created_at, lp.created_by
FROM loan_payments lp
JOIN loans l ON l.id = lp.loan_id
JOIN customers c ON c.id = l.customer_id
LEFT JOIN customer_documents cd ON cd.customer_id = c.id
WHERE lp.surplus > 0
ORDER BY lp.created_at DESC
```

---

## CAMPOS DE AUDITORÍA (BaseEntity)

Todas las tablas heredan de `BaseEntity`:
- `id` (UUID) — PK, generado en app con `UUID.randomUUID()`
- `created_at` (Instant) — seteado en el mapper al crear
- `created_by` (String) — username (sub) del JWT via ActorProvider
- `created_by_name` (String) — nombre display del JWT via ActorProvider
- `updated_at` (Instant) — seteado en el mapper al actualizar
- `updated_by` (String) — username del JWT al actualizar
- `updated_by_name` (String) — nombre display al actualizar
- `version` (Long) — optimistic locking con `@Version` de Spring Data

`BaseEntity` implementa `Persistable<UUID>` con campo `@Transient newEntity` para controlar INSERT vs UPDATE en R2DBC.

---

## PRECONDICIONES DE BD ANTES DE ARRANCAR

```sql
-- Secuencias de códigos
INSERT INTO loan_code_sequences (prefix, last_number) VALUES ('P', 0), ('R', 0), ('I', 0), ('D', 0);

-- Series de comprobantes (ajustar a las env vars configuradas)
INSERT INTO loan_invoice_series (serie, tipo_comprobante, ultimo_numero)
VALUES ('BBB1', 2, 0),  -- NUBEFACT_SERIE_BOLETA
       ('FFF1', 1, 0),  -- NUBEFACT_SERIE_FACTURA
       ('INT1', 0, 0);  -- comprobantes internos
```

> Si una transacción falla en el cliente SQL (error `25P02`), ejecutar `ROLLBACK;` antes de volver a intentarlo.

---

## CONSULTAS ÚTILES

Los campos `*_encrypted` no se pueden leer desde SQL (AES en el backend).

### Préstamos: capital, total planeado y pagado
```sql
SELECT l.code, l.status, l.amount AS capital, l.tcem, l.total_payment AS total_a_pagar,
       coalesce(sum(p.total_applied), 0) AS pagado
FROM loans l
LEFT JOIN loan_payments p ON p.loan_id = l.id
GROUP BY l.id
ORDER BY l.code;
```

### Comprobantes por préstamo
```sql
SELECT l.code, i.serie, i.numero, i.tipo_comprobante, i.document_type, i.status, i.error_message
FROM loan_invoices i
JOIN loans l ON l.id = i.loan_id
ORDER BY l.code;
```
