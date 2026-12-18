-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Historical accounts receivable ageing
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE FUNCTION fn_receivable_ageing_as_of(
    p_reporting_date DATE
)
RETURNS TABLE (
    invoice_id INTEGER,
    invoice_number VARCHAR,
    customer_code VARCHAR,
    customer_name VARCHAR,
    voyage_code VARCHAR,
    season_year INTEGER,
    invoice_date DATE,
    due_date DATE,
    currency_code VARCHAR,
    outstanding_balance NUMERIC,
    outstanding_balance_zar NUMERIC,
    reporting_date DATE,
    days_overdue INTEGER,
    ageing_bucket VARCHAR,
    ageing_bucket_order INTEGER
)
LANGUAGE SQL
STABLE
AS $$
    SELECT
        ib.invoice_id,
        ib.invoice_number,
        ib.customer_code,
        ib.customer_name,
        ib.voyage_code,
        ib.season_year,
        ib.invoice_date,
        ib.due_date,
        ib.currency_code,
        ib.outstanding_balance,
        ib.outstanding_balance_zar,
        p_reporting_date,

        p_reporting_date - ib.due_date AS days_overdue,

        CASE
            WHEN p_reporting_date <= ib.due_date
                THEN 'CURRENT'
            WHEN p_reporting_date - ib.due_date <= 30
                THEN '1-30 DAYS'
            WHEN p_reporting_date - ib.due_date <= 60
                THEN '31-60 DAYS'
            WHEN p_reporting_date - ib.due_date <= 90
                THEN '61-90 DAYS'
            ELSE '90+ DAYS'
        END AS ageing_bucket,

        CASE
            WHEN p_reporting_date <= ib.due_date THEN 1
            WHEN p_reporting_date - ib.due_date <= 30 THEN 2
            WHEN p_reporting_date - ib.due_date <= 60 THEN 3
            WHEN p_reporting_date - ib.due_date <= 90 THEN 4
            ELSE 5
        END AS ageing_bucket_order

    FROM fn_invoice_balances_as_of(p_reporting_date) ib

    WHERE ib.outstanding_balance > 0;
$$;