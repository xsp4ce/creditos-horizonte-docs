ALTER TABLE loans
    ADD COLUMN renewed_from_loan_id UUID REFERENCES loans (id),
    ADD COLUMN cash_disbursed NUMERIC(12, 2);

UPDATE loans SET cash_disbursed = amount WHERE cash_disbursed IS NULL;

ALTER TABLE loans
    ALTER COLUMN cash_disbursed SET NOT NULL;

CREATE INDEX idx_loans_renewed_from_loan_id ON loans (renewed_from_loan_id);
