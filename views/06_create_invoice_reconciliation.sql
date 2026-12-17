-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Invoice header and line item reconciliation
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_invoice_reconciliation AS

WITH item_totals AS (
    SELECT
        invoice_id,
        COUNT(*) AS total_items,
        SUM(carton_quantity) AS total_cartons,
        SUM(nett_weight_kg) AS total_nett_weight_kg,
        SUM(line_total) AS calculated_total
    FROM invoice_items
    GROUP BY invoice_id
),
reconciliation AS (
    SELECT
        i.invoice_id,
        i.invoice_number,
        c.customer_code,
        c.customer_name,
        v.voyage_code,
        v.season_year,
        i.invoice_date,
        i.status AS invoice_status,
        i.currency_code,
        i.exchange_rate,
        COALESCE(it.total_items, 0) AS total_items,
        COALESCE(it.total_cartons, 0) AS total_cartons,
        COALESCE(it.total_nett_weight_kg, 0) AS total_nett_weight_kg,
        i.invoice_total,
        COALESCE(it.calculated_total, 0) AS calculated_total,
        i.invoice_total
            - COALESCE(it.calculated_total, 0) AS difference
    FROM invoices i
    JOIN customers c
        ON c.customer_id = i.customer_id
    JOIN voyages v
        ON v.voyage_id = i.voyage_id
    LEFT JOIN item_totals it
        ON it.invoice_id = i.invoice_id
)
SELECT
    *,
    ROUND(difference * exchange_rate, 2) AS difference_zar,
    CASE
        WHEN total_items = 0 THEN 'MISSING_ITEMS'
        WHEN difference > 0 THEN 'OVERBILLED'
        WHEN difference < 0 THEN 'UNDERBILLED'
        ELSE 'RECONCILED'
    END AS reconciliation_status
FROM reconciliation;