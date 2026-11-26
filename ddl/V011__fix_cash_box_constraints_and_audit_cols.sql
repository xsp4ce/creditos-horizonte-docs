ALTER TABLE cash_box
    ADD CONSTRAINT uq_cash_box_created_by_date UNIQUE (created_by, date),
    ADD COLUMN created_by_name VARCHAR(255),
    ADD COLUMN updated_by_name VARCHAR(255);

CREATE INDEX idx_cash_box_created_by_date ON cash_box (created_by, date);
