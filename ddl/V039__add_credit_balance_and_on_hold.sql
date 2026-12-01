ALTER TABLE loans
    ADD COLUMN credit_balance NUMERIC(12, 2) NOT NULL DEFAULT 0,
    ADD COLUMN on_hold_since DATE;

ALTER TABLE loan_payments
    ADD COLUMN credit_amount NUMERIC(12, 2) NOT NULL DEFAULT 0;
