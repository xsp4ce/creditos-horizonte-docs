-- DDL: Agregar columnas created_by_name y updated_by_name a las tablas de configuración
-- que fueron recreadas en V005 sin esas columnas requeridas por BaseEntity.

ALTER TABLE loan_rate_config
    ADD COLUMN IF NOT EXISTS created_by_name  VARCHAR(255),
    ADD COLUMN IF NOT EXISTS updated_by_name  VARCHAR(255);

ALTER TABLE loan_charge_config
    ADD COLUMN IF NOT EXISTS created_by_name  VARCHAR(255),
    ADD COLUMN IF NOT EXISTS updated_by_name  VARCHAR(255);
