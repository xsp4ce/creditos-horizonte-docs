BEGIN;

ALTER TABLE loans         ADD COLUMN observations VARCHAR(500);
ALTER TABLE loan_payments ADD COLUMN observations VARCHAR(500);
ALTER TABLE loan_refunds  ADD COLUMN observations VARCHAR(500);

COMMIT;
