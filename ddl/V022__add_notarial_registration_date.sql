BEGIN;

ALTER TABLE customer_legal_documents ADD COLUMN notarial_registration_date DATE;

UPDATE customer_legal_documents
SET notarial_expiration_date = NULL
WHERE notarial_letter_type_id = 2;

COMMIT;
