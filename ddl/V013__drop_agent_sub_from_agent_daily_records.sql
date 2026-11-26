ALTER TABLE agent_daily_records DROP COLUMN agent_sub;

ALTER TABLE agent_daily_records
    ADD CONSTRAINT uq_agent_daily_records_created_by_date UNIQUE (created_by, date),
    ADD COLUMN created_by_name VARCHAR(255),
    ADD COLUMN updated_by_name VARCHAR(255);

CREATE INDEX idx_agent_daily_records_created_by_date ON agent_daily_records (created_by, date);
