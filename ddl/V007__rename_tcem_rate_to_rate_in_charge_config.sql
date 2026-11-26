-- DDL: Renombrar tcem_rate a rate en loan_charge_config
ALTER TABLE loan_charge_config RENAME COLUMN tcem_rate TO rate;
