-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Identify inconsistent invoice statuses
-- Expected: No discrepancies
-- =====================================================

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
        i.invoice_number,
        i.currency_code,
        i.status,
        i.invoice_total,
        COALESCE(c.total_credits, 0) AS total_credits,
        COALESCE(p.total_payments, 0) AS total_payments,
        i.invoice_total
            - COALESCE(c.total_credits, 0)
            - COALESCE(p.total_payments, 0) AS outstanding_balance
    FROM invoices i
    LEFT JOIN credit_totals c
        ON c.original_invoice_id = i.invoice_id
    LEFT JOIN payment_totals p
        ON p.invoice_id = i.invoice_id
    WHERE i.status NOT IN ('DRAFT', 'CANCELLED')
),
status_validation AS (
    SELECT *,
        CASE
            WHEN outstanding_balance < 0
                THEN 'OVERPAID'
            WHEN outstanding_balance = 0
                THEN 'PAID'
            WHEN total_payments > 0
                THEN 'PARTIALLY_PAID'
            ELSE 'APPROVED'
        END AS expected_status
    FROM invoice_balances
)
SELECT
    invoice_number,
    currency_code,
    invoice_total,
    total_credits,
    total_payments,
    outstanding_balance,
    status AS current_status,
    expected_status
FROM status_validation
WHERE status <> expected_status
ORDER BY invoice_number;