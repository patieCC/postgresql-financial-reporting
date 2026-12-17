-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Seasonal financial performance summary
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_season_financial_summary AS

WITH season_customers AS (
    SELECT
        season_year,
        COUNT(DISTINCT customer_id) AS total_customers
    FROM vw_invoice_financial_summary
    GROUP BY season_year
)
SELECT
    v.season_year,

    COUNT(v.voyage_id) AS total_voyages,

    COUNT(v.voyage_id) FILTER (
        WHERE v.voyage_status = 'ARRIVED'
    ) AS completed_voyages,

    COALESCE(c.total_customers, 0) AS total_customers,

    SUM(v.total_invoices) AS total_invoices,

    SUM(v.settled_invoices) AS settled_invoices,

    SUM(v.outstanding_invoices) AS outstanding_invoices,

    SUM(v.total_invoiced_zar) AS total_invoiced_zar,

    SUM(v.total_credits_zar) AS total_credits_zar,

    SUM(v.net_invoiced_zar) AS net_invoiced_zar,

    SUM(v.total_payments_zar) AS total_payments_zar,

    SUM(v.outstanding_balance_zar) AS outstanding_balance_zar,

    COALESCE(
        ROUND(
            SUM(v.total_payments_zar) * 100.0
            / NULLIF(SUM(v.net_invoiced_zar), 0),
            2
        ),
        0
    ) AS collection_percentage

FROM vw_voyage_financial_summary v

LEFT JOIN season_customers c
    ON c.season_year = v.season_year

GROUP BY
    v.season_year,
    c.total_customers;