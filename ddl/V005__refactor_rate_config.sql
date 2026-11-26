-- DDL: Refactor loan_rate_config y loans para usar TCEM como tasa mensual
-- Ejecutar manualmente en PostgreSQL (el proyecto no usa Flyway/Liquibase)

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. REFACTOR loan_rate_config
--    Antes: annual_interest_rate, annual_penalty_rate, disbursement_commission_rate
--    Ahora: code (TCEM | INTERES_MORATORIO), rate
--    Cada tipo de tasa es una fila. Solo 1 activo por code a la vez.
-- ─────────────────────────────────────────────────────────────────────────────

-- Borrar tabla existente y recrear con nueva estructura
DROP TABLE IF EXISTS loan_rate_config;

CREATE TABLE loan_rate_config (
    id              UUID            PRIMARY KEY,
    code            VARCHAR(50)     NOT NULL,   -- 'TCEM' | 'INTERES_MORATORIO'
    rate            DECIMAL(10, 6)  NOT NULL,   -- tasa decimal ej: 0.100000 = 10%
    active          BOOLEAN         NOT NULL    DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL,
    created_by      VARCHAR(255)    NOT NULL,
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(255),
    version         BIGINT,
    CONSTRAINT loan_rate_config_code_active_unique UNIQUE (code, active)
);

-- Seed: valores iniciales
-- TCEM = 10% mensual (suma de cargos activos: interés comp + infocorp + recaudo + cobertura)
-- INTERES_MORATORIO = 5% mensual sobre saldo vencido por día de mora
INSERT INTO loan_rate_config (id, code, rate, active, created_at, created_by, version)
VALUES
    (gen_random_uuid(), 'TCEM',               0.100000, TRUE, NOW(), 'system', 0),
    (gen_random_uuid(), 'INTERES_MORATORIO',  0.050000, TRUE, NOW(), 'system', 0);


-- ─────────────────────────────────────────────────────────────────────────────
-- 2. REFACTOR loan_charge_config
--    Agrega columna tcem_rate (porcentaje que aporta al TCEM)
--    Renombra 'rate' a 'tcem_rate' para mayor claridad
-- ─────────────────────────────────────────────────────────────────────────────

-- Recrear tabla con nueva estructura
DROP TABLE IF EXISTS loan_charge_config;

CREATE TABLE loan_charge_config (
    id              UUID            PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL,
    tcem_rate       DECIMAL(10, 6)  NOT NULL,   -- porcentaje que aporta al TCEM
    display_order   INT             NOT NULL,
    active          BOOLEAN         NOT NULL    DEFAULT TRUE,
    created_at      TIMESTAMPTZ     NOT NULL,
    created_by      VARCHAR(255)    NOT NULL,
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(255),
    version         BIGINT
);

-- Seed: los cuatro conceptos que componen el TCEM
-- La suma de sus tcem_rate debe coincidir con el TCEM en loan_rate_config
INSERT INTO loan_charge_config (id, name, tcem_rate, display_order, active, created_at, created_by, version)
VALUES
    (gen_random_uuid(), 'Interés Compensatorio', 0.065000, 1, TRUE, NOW(), 'system', 0),
    (gen_random_uuid(), 'Infocorp',              0.009295, 2, TRUE, NOW(), 'system', 0),
    (gen_random_uuid(), 'Recaudo',               0.004648, 3, TRUE, NOW(), 'system', 0),
    (gen_random_uuid(), 'Cobertura',             0.009295, 4, TRUE, NOW(), 'system', 0);
-- Suma: 0.065 + 0.009295 + 0.004648 + 0.009295 = 0.088238 (~8.82%)
-- Ajustar estos valores para que coincidan con el TCEM deseado (10%)


-- ─────────────────────────────────────────────────────────────────────────────
-- 3. REFACTOR loans
--    Quitar: annual_interest_rate, disbursement_commission_rate
--    Renombrar: annual_penalty_rate -> penalty_rate
--    Agregar: tcem (snapshot del TCEM al momento de crear el préstamo)
-- ─────────────────────────────────────────────────────────────────────────────

-- Agregar tcem
ALTER TABLE loans
    ADD COLUMN IF NOT EXISTS tcem DECIMAL(10, 6);

-- Copiar annual_interest_rate a tcem como aproximación temporal
-- (los préstamos existentes usaban tasa anual, no mensual — ajustar manualmente si aplica)
UPDATE loans SET tcem = annual_interest_rate / 12;

-- Hacer tcem NOT NULL después del UPDATE
ALTER TABLE loans
    ALTER COLUMN tcem SET NOT NULL;

-- Renombrar annual_penalty_rate a penalty_rate
ALTER TABLE loans
    RENAME COLUMN annual_penalty_rate TO penalty_rate;

-- Eliminar columnas que ya no aplican
ALTER TABLE loans
    DROP COLUMN IF EXISTS annual_interest_rate,
    DROP COLUMN IF EXISTS disbursement_commission_rate;
