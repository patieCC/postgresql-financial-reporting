-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Accounts receivable ageing analysis
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_accounts_receivable_ageing AS

WITH ageing AS (
    SELECT
        invoice_id,
        invoice_number,
        customer_id,
        customer_code,
        customer_name,
        country,
        season_year,
        voyage_code,
        invoice_date,
        due_date,
        currency_code,
        invoice_status,
        outstanding_balance,
        outstanding_balance_zar,
        CURRENT_DATE AS reporting_date,
        CURRENT_DATE - due_date AS days_overdue
    FROM vw_invoice_financial_summary
    WHERE outstanding_balance > 0
)
SELECT
    *,
    CASE
        WHEN days_overdue <= 0 THEN 'CURRENT'
        WHEN days_overdue <= 30 THEN '1-30 DAYS'
        WHEN days_overdue <= 60 THEN '31-60 DAYS'
        WHEN days_overdue <= 90 THEN '61-90 DAYS'
        ELSE '90+ DAYS'
    END AS ageing_bucket,

    CASE
        WHEN days_overdue <= 0 THEN 1
        WHEN days_overdue <= 30 THEN 2
        WHEN days_overdue <= 60 THEN 3
        WHEN days_overdue <= 90 THEN 4
        ELSE 5
    END AS ageing_bucket_order

FROM ageing;