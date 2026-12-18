
-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Validate reporting functions
-- =====================================================

WITH validation_results AS (

    -- Test 1: Historical invoice balances
    SELECT
        'Historical invoice balances' AS test_name,
        COUNT(*)::TEXT AS actual_value,
        '7' AS expected_value,
        CASE
            WHEN COUNT(*) = 7
             AND SUM(outstanding_balance_zar) = 1072650
            THEN 'PASS'
            ELSE 'FAIL'
        END AS test_status
    FROM fn_invoice_balances_as_of(DATE '2026-06-30')

    UNION ALL

    -- Test 2: Historical receivable ageing
    SELECT
        'Historical receivable ageing',
        COUNT(*)::TEXT,
        '4',
        CASE
            WHEN COUNT(*) = 4
             AND SUM(outstanding_balance_zar) = 1072650
            THEN 'PASS'
            ELSE 'FAIL'
        END
    FROM fn_receivable_ageing_as_of(DATE '2026-06-30')

    UNION ALL

    -- Test 3: Customer statement closing balance
    SELECT
        'Customer statement closing balance',
        closing_balance::TEXT,
        '14500.00',
        CASE
            WHEN closing_balance = 14500
            THEN 'PASS'
            ELSE 'FAIL'
        END
    FROM (
        SELECT running_balance AS closing_balance
        FROM fn_customer_statement(
            1,
            DATE '2026-06-01',
            DATE '2026-08-31'
        )
        ORDER BY
            transaction_date DESC,
            CASE transaction_type
                WHEN 'OPENING BALANCE' THEN 0
                WHEN 'INVOICE' THEN 1
                WHEN 'CREDIT NOTE' THEN 2
                WHEN 'PAYMENT' THEN 3
            END DESC,
            reference_number DESC
        LIMIT 1
    ) statement_closing

    UNION ALL

    -- Test 4: Season financial summary
    SELECT
        '2026 season financial summary',
        outstanding_balance_zar::TEXT,
        '1518600.00',
        CASE
            WHEN total_invoiced_zar = 2404600
             AND total_credits_zar = 211600
             AND net_invoiced_zar = 2193000
             AND total_payments_zar = 674400
             AND outstanding_balance_zar = 1518600
            THEN 'PASS'
            ELSE 'FAIL'
        END
    FROM fn_season_financial_summary(2026)
)

SELECT *
FROM validation_results
ORDER BY test_name;
