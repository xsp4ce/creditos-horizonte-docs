-- DDL: Comprobantes electrónicos NubeFact
-- Ejecutar manualmente en PostgreSQL (el proyecto no usa Flyway/Liquibase)

CREATE TABLE loan_invoice_series (
    serie             VARCHAR(4)  PRIMARY KEY,
    tipo_comprobante  INT         NOT NULL,
    ultimo_numero     INT         NOT NULL DEFAULT 0
);

INSERT INTO loan_invoice_series (serie, tipo_comprobante, ultimo_numero)
VALUES ('B001', 2, 0),
       ('F001', 1, 0);

CREATE TABLE loan_invoices (
    id                  UUID            PRIMARY KEY,
    loan_id             UUID            NOT NULL REFERENCES loans(id),
    serie               VARCHAR(4)      NOT NULL,
    numero              INT             NOT NULL,
    tipo_comprobante    INT             NOT NULL,
    status              VARCHAR(20)     NOT NULL DEFAULT 'PENDING',
    nubefact_enlace     TEXT,
    enlace_pdf          TEXT,
    enlace_xml          TEXT,
    enlace_cdr          TEXT,
    aceptada_por_sunat  BOOLEAN,
    sunat_description   TEXT,
    total_gravada       DECIMAL(14, 2),
    total_igv           DECIMAL(14, 2),
    total               DECIMAL(14, 2),
    error_message       TEXT,
    created_at          TIMESTAMPTZ     NOT NULL,
    created_by          VARCHAR(255)    NOT NULL,
    updated_at          TIMESTAMPTZ,
    updated_by          VARCHAR(255),
    version             BIGINT,
    UNIQUE (serie, numero)
);
