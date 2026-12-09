ALTER TABLE loans
    ADD COLUMN reversed_at TIMESTAMPTZ,
    ADD COLUMN reversed_by VARCHAR(255);

UPDATE loans
SET reversed_at = updated_at,
    reversed_by = updated_by
WHERE status = 'REVERSED'
  AND reversed_at IS NULL;
