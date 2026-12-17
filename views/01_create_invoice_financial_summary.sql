-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Consolidated invoice financial summary
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_invoice_financial_summary AS

WITH credit_totals AS (
    SELECT
        original_invoice_id,
        SUM(credit_amount) AS total_credits
    FROM credit_notes
    WHERE status = 'APPROVED'
    GROUP BY original_invoice_id
),
payment_totals AS (
    SELECT
        invoice_id,
        SUM(payment_amount) AS total_payments
    FROM payments
    WHERE status = 'CONFIRMED'
    GROUP BY invoice_id
),
invoice_balances AS (
    SELECT
        i.invoice_id,
        i.invoice_number,
        c.customer_id,
        c.customer_code,
        c.customer_name,
        c.country,
        v.voyage_id,
        v.voyage_code,
        v.vessel_name,
        v.season_year,
        i.invoice_date,
        i.due_date,
        i.currency_code,
        i.exchange_rate,
        i.status AS invoice_status,
        i.invoice_total,
        COALESCE(ct.total_credits, 0) AS total_credits,
        COALESCE(pt.total_payments, 0) AS total_payments,
        i.invoice_total
            - COALESCE(ct.total_credits, 0) AS net_invoice_total,
        i.invoice_total
            - COALESCE(ct.total_credits, 0)
            - COALESCE(pt.total_payments, 0) AS outstanding_balance
    FROM invoices i
    JOIN customers c
        ON c.customer_id = i.customer_id
    JOIN voyages v
        ON v.voyage_id = i.voyage_id
    LEFT JOIN credit_totals ct
        ON ct.original_invoice_id = i.invoice_id
    LEFT JOIN payment_totals pt
        ON pt.invoice_id = i.invoice_id
    WHERE i.status NOT IN ('DRAFT', 'CANCELLED')
)
SELECT
    *,
    ROUND(invoice_total * exchange_rate, 2) AS invoice_total_zar,
    ROUND(total_credits * exchange_rate, 2) AS total_credits_zar,
    ROUND(total_payments * exchange_rate, 2) AS total_payments_zar,
    ROUND(net_invoice_total * exchange_rate, 2) AS net_invoice_total_zar,
    ROUND(outstanding_balance * exchange_rate, 2) AS outstanding_balance_zar
FROM invoice_balances;