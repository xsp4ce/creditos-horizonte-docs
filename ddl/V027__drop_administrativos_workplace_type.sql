BEGIN;

UPDATE customer_employment_info
SET workplace_type_id = (SELECT id FROM workplace_types WHERE code = 'GOB'),
    updated_at = now(), version = version + 1
WHERE workplace_type_id = (SELECT id FROM workplace_types WHERE code = 'ADM');

DELETE FROM workplace_types WHERE code = 'ADM';

COMMIT;
