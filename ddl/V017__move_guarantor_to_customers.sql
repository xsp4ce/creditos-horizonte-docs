BEGIN;

ALTER TABLE customers
    ADD COLUMN guarantor_id UUID,
    ADD CONSTRAINT fk_customers_guarantor FOREIGN KEY (guarantor_id) REFERENCES customers (id),
    ADD CONSTRAINT chk_customers_guarantor_not_self CHECK (guarantor_id <> id);

CREATE INDEX idx_customers_guarantor_id ON customers (guarantor_id);

UPDATE customers c
SET guarantor_id = l.notarial_guarantor_id
FROM customer_legal_documents l
WHERE l.customer_id = c.id
  AND l.notarial_guarantor_id IS NOT NULL
  AND l.notarial_guarantor_id <> c.id;

ALTER TABLE customer_legal_documents DROP COLUMN notarial_guarantor_id;

COMMIT;
