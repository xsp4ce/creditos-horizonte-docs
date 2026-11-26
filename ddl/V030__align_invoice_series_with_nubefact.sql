BEGIN;

UPDATE loan_invoice_series SET ultimo_numero = 30, tipo_comprobante = 1 WHERE serie = 'FFF1';

INSERT INTO loan_invoice_series (serie, tipo_comprobante, ultimo_numero) VALUES ('BBB1', 2, 1);

COMMIT;
