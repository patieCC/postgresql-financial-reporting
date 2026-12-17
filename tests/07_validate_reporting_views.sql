-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Cross-view financial reconciliation
-- =====================================================

WITH reporting_totals AS (

    SELECT
        'Invoice Summary' AS reporting_view,
        SUM(invoice_total_zar) AS total_invoiced,
        SUM(total_credits_zar) AS total_credits,
        SUM(net_invoice_total_zar) AS net_invoiced,
        SUM(total_payments_zar) AS total_payments,
        SUM(outstanding_balance_zar) AS outstanding_balance
    FROM vw_invoice_financial_summary

    UNION ALL

    SELECT
        'Customer Summary',
        SUM(total_invoiced_zar),
        SUM(total_credits_zar),
        SUM(net_invoiced_zar),
        SUM(total_payments_zar),
        SUM(outstanding_balance_zar)
    FROM vw_customer_account_summary

    UNION ALL

    SELECT
        'Voyage Summary',
        SUM(total_invoiced_zar),
        SUM(total_credits_zar),
        SUM(net_invoiced_zar),
        SUM(total_payments_zar),
        SUM(outstanding_balance_zar)
    FROM vw_voyage_financial_summary

    UNION ALL

    SELECT
        'Season Summary',
        SUM(total_invoiced_zar),
        SUM(total_credits_zar),
        SUM(net_invoiced_zar),
        SUM(total_payments_zar),
        SUM(outstanding_balance_zar)
    FROM vw_season_financial_summary
)
SELECT
    *,
    CASE
        WHEN total_invoiced - total_credits = net_invoiced
         AND net_invoiced - total_payments = outstanding_balance
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM reporting_totals;