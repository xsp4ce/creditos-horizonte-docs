BEGIN;

INSERT INTO loan_invoice_series (serie, tipo_comprobante, ultimo_numero) VALUES ('INT1', 0, 0);

UPDATE loan_invoices i
SET serie = 'INT1', numero = r.n
FROM (SELECT id, row_number() OVER (ORDER BY created_at) AS n
      FROM loan_invoices WHERE document_type = 'INTERNO') r
WHERE i.id = r.id;

UPDATE loan_invoice_series
SET ultimo_numero = (SELECT count(*) FROM loan_invoices WHERE document_type = 'INTERNO')
WHERE serie = 'INT1';

COMMIT;
