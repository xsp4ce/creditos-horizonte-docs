ALTER TABLE loan_refunds ADD COLUMN refunded_by VARCHAR(100);

UPDATE loan_refunds SET refunded_by = updated_by
WHERE status = 'DEVUELTO' AND refunded_by IS NULL;

CREATE INDEX idx_loan_refunds_refunded_by ON loan_refunds (refunded_by);
