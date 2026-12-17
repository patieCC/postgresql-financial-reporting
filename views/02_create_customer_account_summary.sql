-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Customer-level financial account summary
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_customer_account_summary AS

SELECT
    c.customer_id,
    c.customer_code,
    c.customer_name,
    c.country,
    c.currency_code AS customer_currency,
    c.payment_terms_days,
    c.is_active,

    COUNT(f.invoice_id) AS total_invoices,

    COUNT(f.invoice_id) FILTER (
        WHERE f.outstanding_balance = 0
    ) AS settled_invoices,

    COUNT(f.invoice_id) FILTER (
        WHERE f.outstanding_balance > 0
    ) AS outstanding_invoices,

    COALESCE(SUM(f.invoice_total_zar), 0) AS total_invoiced_zar,

    COALESCE(SUM(f.total_credits_zar), 0) AS total_credits_zar,

    COALESCE(SUM(f.net_invoice_total_zar), 0) AS net_invoiced_zar,

    COALESCE(SUM(f.total_payments_zar), 0) AS total_payments_zar,

    COALESCE(SUM(f.outstanding_balance_zar), 0) AS outstanding_balance_zar

FROM customers c

LEFT JOIN vw_invoice_financial_summary f
    ON f.customer_id = c.customer_id

GROUP BY
    c.customer_id,
    c.customer_code,
    c.customer_name,
    c.country,
    c.currency_code,
    c.payment_terms_days,
    c.is_active;