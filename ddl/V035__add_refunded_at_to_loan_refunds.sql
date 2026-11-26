ALTER TABLE loan_refunds ADD COLUMN refunded_at TIMESTAMPTZ;

UPDATE loan_refunds SET refunded_at = updated_at WHERE status = 'DEVUELTO' AND refunded_at IS NULL;

CREATE INDEX idx_loan_refunds_refunded_at ON loan_refunds (refunded_at);
