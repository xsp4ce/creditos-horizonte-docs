CREATE TABLE notifications (
    id              UUID PRIMARY KEY,
    type            VARCHAR(50)              NOT NULL,
    recipient_role  VARCHAR(20),
    recipient_sub   VARCHAR(100),
    reference_date  DATE,
    amount          NUMERIC(12, 2),
    expected_amount NUMERIC(12, 2),
    details         TEXT,
    read_at         TIMESTAMPTZ,
    read_by         VARCHAR(100),
    created_at      TIMESTAMPTZ              NOT NULL,
    created_by      VARCHAR(100),
    created_by_name VARCHAR(150),
    updated_at      TIMESTAMPTZ,
    updated_by      VARCHAR(100),
    updated_by_name VARCHAR(150),
    version         BIGINT                   NOT NULL DEFAULT 0,
    CONSTRAINT chk_notifications_recipient CHECK (recipient_role IS NOT NULL OR recipient_sub IS NOT NULL)
);

CREATE INDEX idx_notifications_recipient_role ON notifications (recipient_role, created_at DESC);
CREATE INDEX idx_notifications_recipient_sub ON notifications (recipient_sub, created_at DESC);
