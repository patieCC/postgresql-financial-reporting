-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Voyage-level financial summary
-- Reporting currency: ZAR
-- =====================================================

CREATE OR REPLACE VIEW vw_voyage_financial_summary AS

SELECT
    v.voyage_id,
    v.voyage_code,
    v.vessel_name,
    v.season_year,
    v.port_of_loading,
    v.port_of_discharge,
    v.estimated_departure_date,
    v.actual_departure_date,
    v.status AS voyage_status,

    COUNT(DISTINCT f.customer_id) AS total_customers,

    COUNT(f.invoice_id) AS total_invoices,

    COUNT(f.invoice_id) FILTER (
        WHERE f.outstanding_balance = 0
    ) AS settled_invoices,

    COUNT(f.invoice_id) FILTER (
        WHERE f.outstanding_balance > 0
    ) AS outstanding_invoices,

    COALESCE(SUM(f.invoice_total_zar), 0) AS total_invoiced_zar,

    COALESCE(SUM(f.total_credits_zar), 0) AS total_credits_zar,

    COALESCE(SUM(f.net_invoice_total_zar), 0) AS net_invoiced_zar,

    COALESCE(SUM(f.total_payments_zar), 0) AS total_payments_zar,

    COALESCE(SUM(f.outstanding_balance_zar), 0) AS outstanding_balance_zar

FROM voyages v

LEFT JOIN vw_invoice_financial_summary f
    ON f.voyage_id = v.voyage_id

GROUP BY
    v.voyage_id,
    v.voyage_code,
    v.vessel_name,
    v.season_year,
    v.port_of_loading,
    v.port_of_discharge,
    v.estimated_departure_date,
    v.actual_departure_date,
    v.status;