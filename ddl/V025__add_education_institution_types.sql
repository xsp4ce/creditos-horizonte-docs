BEGIN;

UPDATE workplace_types
SET description = 'Gerencia Regional de Educación', updated_at = now(), version = version + 1
WHERE id = 1 AND code = 'GER';

CREATE TABLE education_institution_types (
    id           BIGSERIAL     PRIMARY KEY,
    code         VARCHAR(20)   NOT NULL UNIQUE,
    description  VARCHAR(100)  NOT NULL,
    active       BOOLEAN       NOT NULL DEFAULT true,
    created_at   TIMESTAMP     NOT NULL DEFAULT now(),
    created_by   VARCHAR(100),
    updated_at   TIMESTAMP,
    updated_by   VARCHAR(100),
    version      BIGINT        NOT NULL DEFAULT 0
);

INSERT INTO education_institution_types (code, description)
VALUES ('INS', 'Instituto'),
       ('GRELL', 'GRELL');

ALTER TABLE customer_employment_info
    ADD COLUMN education_institution_type_id BIGINT REFERENCES education_institution_types (id);

COMMIT;
