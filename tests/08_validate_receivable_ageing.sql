-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Validate accounts receivable ageing
-- Expected: PASS
-- =====================================================

WITH invoice_totals AS (
    SELECT
        COUNT(*) AS expected_invoice_count,
        COALESCE(SUM(outstanding_balance_zar), 0)
            AS expected_balance
    FROM vw_invoice_financial_summary
    WHERE outstanding_balance > 0
),
ageing_totals AS (
    SELECT
        COUNT(*) AS actual_invoice_count,
        COUNT(DISTINCT invoice_id) AS unique_invoice_count,
        COALESCE(SUM(outstanding_balance_zar), 0)
            AS actual_balance
    FROM vw_accounts_receivable_ageing
)
SELECT
    i.expected_invoice_count,
    a.actual_invoice_count,
    a.unique_invoice_count,
    i.expected_balance,
    a.actual_balance,
    i.expected_balance - a.actual_balance AS difference,
    CASE
        WHEN i.expected_invoice_count = a.actual_invoice_count
         AND a.actual_invoice_count = a.unique_invoice_count
         AND i.expected_balance = a.actual_balance
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status
FROM invoice_totals i
CROSS JOIN ageing_totals a;