CREATE TABLE general_balance_daily_records
(
    id              UUID                     NOT NULL PRIMARY KEY,
    date            DATE                     NOT NULL,
    previous_cash   NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    cash_delivered  NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    collections     NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    agent_credit    NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    agent_charge    NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    vouchers        NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    refunds         NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    cash_on_hand    NUMERIC(12, 2) DEFAULT 0 NOT NULL,
    created_at      TIMESTAMPTZ,
    created_by      VARCHAR(100),
    created_by_name VARCHAR(150),
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(100),
    updated_by_name VARCHAR(150),
    version         BIGINT         DEFAULT 1 NOT NULL,
    CONSTRAINT uq_general_balance_daily_records_date UNIQUE (date)
);

CREATE TABLE general_balance_income_lines
(
    id              UUID              NOT NULL PRIMARY KEY,
    balance_id      UUID              NOT NULL REFERENCES general_balance_daily_records ON DELETE CASCADE,
    category        VARCHAR(50)       NOT NULL,
    description     VARCHAR(200),
    amount          NUMERIC(12, 2)    NOT NULL,
    display_order   INTEGER DEFAULT 1 NOT NULL,
    created_at      TIMESTAMPTZ,
    created_by      VARCHAR(100),
    created_by_name VARCHAR(150),
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(100),
    updated_by_name VARCHAR(150),
    version         BIGINT  DEFAULT 1 NOT NULL
);

CREATE INDEX idx_general_balance_income_lines_balance_id ON general_balance_income_lines (balance_id);

CREATE TABLE general_balance_expense_lines
(
    id              UUID              NOT NULL PRIMARY KEY,
    balance_id      UUID              NOT NULL REFERENCES general_balance_daily_records ON DELETE CASCADE,
    description     VARCHAR(200)      NOT NULL,
    amount          NUMERIC(12, 2)    NOT NULL,
    display_order   INTEGER DEFAULT 1 NOT NULL,
    created_at      TIMESTAMPTZ,
    created_by      VARCHAR(100),
    created_by_name VARCHAR(150),
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(100),
    updated_by_name VARCHAR(150),
    version         BIGINT  DEFAULT 1 NOT NULL
);

CREATE INDEX idx_general_balance_expense_lines_balance_id ON general_balance_expense_lines (balance_id);
