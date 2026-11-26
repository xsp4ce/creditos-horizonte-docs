BEGIN;

ALTER TABLE customer_legal_documents
    ADD COLUMN power_letter_revoked BOOLEAN NOT NULL DEFAULT FALSE;

CREATE INDEX idx_customer_legal_documents_power_letter_revoked
    ON customer_legal_documents (customer_id)
    WHERE power_letter_revoked;

COMMIT;
