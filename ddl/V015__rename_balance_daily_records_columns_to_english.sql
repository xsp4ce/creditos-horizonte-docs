ALTER TABLE balance_daily_records RENAME COLUMN caja_anterior   TO previous_cash;
ALTER TABLE balance_daily_records RENAME COLUMN dinero_entregado TO cash_delivered;
ALTER TABLE balance_daily_records RENAME COLUMN cobranza         TO collections;
ALTER TABLE balance_daily_records RENAME COLUMN abono_agente     TO agent_credit;
ALTER TABLE balance_daily_records RENAME COLUMN cargo_agente     TO agent_charge;
ALTER TABLE balance_daily_records RENAME COLUMN vales            TO vouchers;
ALTER TABLE balance_daily_records RENAME COLUMN devoluciones     TO refunds;
ALTER TABLE balance_daily_records RENAME COLUMN dinero_en_caja   TO cash_on_hand;
