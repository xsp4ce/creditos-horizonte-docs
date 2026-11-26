BEGIN;

CREATE TABLE reference_types (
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

INSERT INTO reference_types (id, code, description, created_by)
VALUES (1, 'PER', 'Persona', 'system'),
       (2, 'PUB', 'Publicidad', 'system'),
       (3, 'RED', 'Red social', 'system');

SELECT setval(pg_get_serial_sequence('reference_types', 'id'), (SELECT MAX(id) FROM reference_types));

ALTER TABLE customer_references
    ADD COLUMN reference_type_id BIGINT,
    ADD COLUMN detail VARCHAR(100);

UPDATE customer_references SET reference_type_id = 1;

ALTER TABLE customer_references
    ALTER COLUMN reference_type_id SET NOT NULL,
    ALTER COLUMN full_name DROP NOT NULL,
    ALTER COLUMN phone_number DROP NOT NULL,
    ADD CONSTRAINT fk_customer_references_reference_type
        FOREIGN KEY (reference_type_id) REFERENCES reference_types (id);

CREATE INDEX idx_customer_references_reference_type_id ON customer_references (reference_type_id);

COMMIT;
