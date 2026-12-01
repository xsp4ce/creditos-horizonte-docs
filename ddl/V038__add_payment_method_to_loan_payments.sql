ALTER TABLE loan_payments
    ADD COLUMN payment_method VARCHAR(10) NOT NULL DEFAULT 'CASH';

ALTER TABLE loan_payments
    ADD CONSTRAINT chk_loan_payments_payment_method CHECK (payment_method IN ('CASH', 'BANK'));

CREATE INDEX idx_loan_payments_paid_date_payment_method
    ON loan_payments (paid_date, payment_method);
