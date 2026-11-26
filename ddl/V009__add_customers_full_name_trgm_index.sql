-- Requires pg_trgm extension (included in standard PostgreSQL distributions)
CREATE EXTENSION IF NOT EXISTS pg_trgm;

-- Enables fast ILIKE '%query%' searches on customer full name
CREATE INDEX IF NOT EXISTS idx_customers_full_name_trgm
    ON customers USING gin (full_name gin_trgm_ops);
