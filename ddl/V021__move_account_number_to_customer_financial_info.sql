BEGIN;

ALTER TABLE customer_financial_info
    ADD COLUMN account_number_encrypted TEXT,
    ADD COLUMN account_number_hash      VARCHAR(128);

UPDATE customer_financial_info f
SET account_number_encrypted = ba.account_number_encrypted,
    account_number_hash      = ba.account_number_hash
FROM payment_instruments pi
JOIN payment_bank_accounts ba ON ba.payment_instrument_id = pi.id
WHERE pi.customer_id = f.customer_id
  AND pi.role = 'PRIMARY';

ALTER TABLE customer_financial_info
    ALTER COLUMN account_number_encrypted SET NOT NULL,
    ALTER COLUMN account_number_hash SET NOT NULL;

CREATE INDEX idx_customer_financial_info_account_hash ON customer_financial_info (account_number_hash);

DROP TABLE payment_bank_accounts;

COMMIT;
