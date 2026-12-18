-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Customer account statement
-- =====================================================

CREATE OR REPLACE FUNCTION fn_customer_statement(
    p_customer_id INTEGER,
    p_start_date DATE,
    p_end_date DATE
)
RETURNS TABLE (
    transaction_date DATE,
    transaction_type VARCHAR,
    reference_number VARCHAR,
    description TEXT,
    debit NUMERIC,
    credit NUMERIC,
    running_balance NUMERIC,
    currency_code VARCHAR
)
LANGUAGE SQL
STABLE
AS $$

WITH transactions AS (

    -- Opening balance: invoices before the start date
    SELECT
        i.invoice_date AS transaction_date,
        'INVOICE'::VARCHAR AS transaction_type,
        i.invoice_number::VARCHAR AS reference_number,
        'Opening balance - invoice'::TEXT AS description,
        i.invoice_total::NUMERIC AS debit,
        0::NUMERIC AS credit,
        i.currency_code::VARCHAR AS currency_code,
        1 AS sort_order
    FROM invoices i
    WHERE i.customer_id = p_customer_id
      AND i.invoice_date < p_start_date
      AND i.status NOT IN ('DRAFT', 'CANCELLED')

    UNION ALL

    -- Approved credit notes before the start date
    SELECT
        cn.credit_note_date,
        'CREDIT NOTE'::VARCHAR,
        cn.credit_note_number::VARCHAR,
        'Opening balance - credit note'::TEXT,
        0::NUMERIC,
        cn.credit_amount::NUMERIC,
        i.currency_code::VARCHAR,
        2
    FROM credit_notes cn
    JOIN invoices i
        ON i.invoice_id = cn.original_invoice_id
    WHERE i.customer_id = p_customer_id
      AND cn.credit_note_date < p_start_date
      AND cn.status = 'APPROVED'

    UNION ALL

    -- Confirmed payments before the start date
    SELECT
        p.payment_date,
        'PAYMENT'::VARCHAR,
        p.payment_reference::VARCHAR,
        'Opening balance - payment'::TEXT,
        0::NUMERIC,
        p.payment_amount::NUMERIC,
        i.currency_code::VARCHAR,
        3
    FROM payments p
    JOIN invoices i
        ON i.invoice_id = p.invoice_id
    WHERE i.customer_id = p_customer_id
      AND p.payment_date < p_start_date
      AND p.status = 'CONFIRMED'

    UNION ALL

    -- Invoices within the requested period
    SELECT
        i.invoice_date,
        'INVOICE'::VARCHAR,
        i.invoice_number::VARCHAR,
        'Invoice issued'::TEXT,
        i.invoice_total::NUMERIC,
        0::NUMERIC,
        i.currency_code::VARCHAR,
        1
    FROM invoices i
    WHERE i.customer_id = p_customer_id
      AND i.invoice_date BETWEEN p_start_date AND p_end_date
      AND i.status NOT IN ('DRAFT', 'CANCELLED')

    UNION ALL

    -- Approved credit notes within the period
    SELECT
        cn.credit_note_date,
        'CREDIT NOTE'::VARCHAR,
        cn.credit_note_number::VARCHAR,
        cn.reason::TEXT,
        0::NUMERIC,
        cn.credit_amount::NUMERIC,
        i.currency_code::VARCHAR,
        2
    FROM credit_notes cn
    JOIN invoices i
        ON i.invoice_id = cn.original_invoice_id
    WHERE i.customer_id = p_customer_id
      AND cn.credit_note_date BETWEEN p_start_date AND p_end_date
      AND cn.status = 'APPROVED'

    UNION ALL

    -- Confirmed payments within the period
    SELECT
        p.payment_date,
        'PAYMENT'::VARCHAR,
        p.payment_reference::VARCHAR,
        COALESCE(p.remarks, 'Payment received')::TEXT,
        0::NUMERIC,
        p.payment_amount::NUMERIC,
        i.currency_code::VARCHAR,
        3
    FROM payments p
    JOIN invoices i
        ON i.invoice_id = p.invoice_id
    WHERE i.customer_id = p_customer_id
      AND p.payment_date BETWEEN p_start_date AND p_end_date
      AND p.status = 'CONFIRMED'
),

opening_balance AS (
    SELECT
        COALESCE(SUM(debit - credit), 0) AS balance
    FROM transactions
    WHERE transaction_date < p_start_date
),

statement_rows AS (

    SELECT
        p_start_date AS transaction_date,
        'OPENING BALANCE'::VARCHAR AS transaction_type,
        'OPENING'::VARCHAR AS reference_number,
        'Balance brought forward'::TEXT AS description,
        0::NUMERIC AS debit,
        0::NUMERIC AS credit,
        balance AS movement,
        0 AS sort_order
    FROM opening_balance

    UNION ALL

    SELECT
        t.transaction_date,
        t.transaction_type,
        t.reference_number,
        t.description,
        t.debit,
        t.credit,
        t.debit - t.credit,
        t.sort_order
    FROM transactions t
    WHERE t.transaction_date >= p_start_date
)

SELECT
    sr.transaction_date,
    sr.transaction_type,
    sr.reference_number,
    sr.description,
    sr.debit,
    sr.credit,

    SUM(sr.movement) OVER (
        ORDER BY
            sr.transaction_date,
            sr.sort_order,
            sr.reference_number
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_balance,

    c.currency_code

FROM statement_rows sr
CROSS JOIN customers c

WHERE c.customer_id = p_customer_id

ORDER BY
    sr.transaction_date,
    sr.sort_order,
    sr.reference_number;

$$;