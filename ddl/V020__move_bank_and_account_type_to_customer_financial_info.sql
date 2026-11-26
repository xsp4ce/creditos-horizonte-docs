BEGIN;

CREATE TABLE customer_financial_info (
    id               UUID          PRIMARY KEY,
    customer_id      UUID          NOT NULL UNIQUE REFERENCES customers (id) ON DELETE CASCADE,
    bank_type_id     BIGINT        NOT NULL REFERENCES bank_types (id),
    account_type_id  BIGINT        NOT NULL REFERENCES account_types (id),
    created_at       TIMESTAMP     NOT NULL DEFAULT now(),
    created_by       VARCHAR(100),
    created_by_name  VARCHAR(150),
    updated_at       TIMESTAMP,
    updated_by       VARCHAR(100),
    updated_by_name  VARCHAR(150),
    version          BIGINT        NOT NULL DEFAULT 0
);

INSERT INTO customer_financial_info (id, customer_id, bank_type_id, account_type_id, created_at, created_by, version)
SELECT gen_random_uuid(), pi.customer_id, pi.bank_type_id, ba.account_type_id, now(), 'system', 0
FROM payment_instruments pi
JOIN payment_bank_accounts ba ON ba.payment_instrument_id = pi.id
WHERE pi.role = 'PRIMARY';

ALTER TABLE payment_instruments DROP COLUMN bank_type_id;

ALTER TABLE payment_bank_accounts DROP COLUMN account_type_id;

COMMIT;
