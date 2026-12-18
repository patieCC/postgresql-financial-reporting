-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Calculate invoice balances as of a given date
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE FUNCTION fn_invoice_balances_as_of(
    p_reporting_date DATE
)
RETURNS TABLE (
    invoice_id INTEGER,
    invoice_number VARCHAR,
    customer_id INTEGER,
    customer_code VARCHAR,
    customer_name VARCHAR,
    voyage_code VARCHAR,
    season_year INTEGER,
    invoice_date DATE,
    due_date DATE,
    currency_code VARCHAR,
    exchange_rate NUMERIC,
    invoice_total NUMERIC,
    total_credits NUMERIC,
    total_payments NUMERIC,
    net_invoice_total NUMERIC,
    outstanding_balance NUMERIC,
    outstanding_balance_zar NUMERIC,
    reporting_date DATE
)
LANGUAGE SQL
STABLE
AS $$
    WITH credit_totals AS (
        SELECT
            cn.original_invoice_id,
            SUM(cn.credit_amount) AS total_credits
        FROM credit_notes cn
        WHERE cn.status = 'APPROVED'
          AND cn.credit_note_date <= p_reporting_date
        GROUP BY cn.original_invoice_id
    ),
    payment_totals AS (
        SELECT
            p.invoice_id,
            SUM(p.payment_amount) AS total_payments
        FROM payments p
        WHERE p.status = 'CONFIRMED'
          AND p.payment_date <= p_reporting_date
        GROUP BY p.invoice_id
    )
    SELECT
        i.invoice_id,
        i.invoice_number,
        c.customer_id,
        c.customer_code,
        c.customer_name,
        v.voyage_code,
        v.season_year,
        i.invoice_date,
        i.due_date,
        i.currency_code,
        i.exchange_rate,
        i.invoice_total,
        COALESCE(ct.total_credits, 0),
        COALESCE(pt.total_payments, 0),

        i.invoice_total
            - COALESCE(ct.total_credits, 0),

        i.invoice_total
            - COALESCE(ct.total_credits, 0)
            - COALESCE(pt.total_payments, 0),

        ROUND(
            (
                i.invoice_total
                - COALESCE(ct.total_credits, 0)
                - COALESCE(pt.total_payments, 0)
            ) * i.exchange_rate,
            2
        ),

        p_reporting_date

    FROM invoices i

    JOIN customers c
        ON c.customer_id = i.customer_id

    JOIN voyages v
        ON v.voyage_id = i.voyage_id

    LEFT JOIN credit_totals ct
        ON ct.original_invoice_id = i.invoice_id

    LEFT JOIN payment_totals pt
        ON pt.invoice_id = i.invoice_id

    WHERE i.invoice_date <= p_reporting_date
      AND i.status NOT IN ('DRAFT', 'CANCELLED');
$$;