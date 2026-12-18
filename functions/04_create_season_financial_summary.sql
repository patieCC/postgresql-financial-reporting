-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Season financial summary
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE FUNCTION fn_season_financial_summary(
    p_season_year INTEGER
)
RETURNS TABLE (
    season_year INTEGER,
    total_voyages BIGINT,
    total_customers BIGINT,
    total_invoices BIGINT,
    settled_invoices BIGINT,
    outstanding_invoices BIGINT,
    total_invoiced_zar NUMERIC,
    total_credits_zar NUMERIC,
    net_invoiced_zar NUMERIC,
    total_payments_zar NUMERIC,
    outstanding_balance_zar NUMERIC,
    collection_percentage NUMERIC
)
LANGUAGE SQL
STABLE
AS $$

SELECT
    s.season_year,
    s.total_voyages,
    s.total_customers,
    s.total_invoices,
    s.settled_invoices,
    s.outstanding_invoices,
    s.total_invoiced_zar,
    s.total_credits_zar,
    s.net_invoiced_zar,
    s.total_payments_zar,
    s.outstanding_balance_zar,
    s.collection_percentage

FROM vw_season_financial_summary s

WHERE s.season_year = p_season_year;

$$;