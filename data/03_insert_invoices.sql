-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional customer invoices
-- Exchange rate: ZAR per unit of invoice currency
-- =====================================================

INSERT INTO invoices (
    invoice_number,
    customer_id,
    voyage_id,
    invoice_date,
    due_date,
    currency_code,
    exchange_rate,
    invoice_total,
    status
)
SELECT
    s.invoice_number,
    c.customer_id,
    v.voyage_id,
    s.invoice_date,
    s.invoice_date + c.payment_terms_days,
    c.currency_code,
    s.exchange_rate,
    s.invoice_total,
    s.status
FROM (
    VALUES
    ('INV2025-001', 'CUS002', '2025_001', DATE '2025-06-02', 20.50, 15000.00, 'PAID'),
    ('INV2025-002', 'CUS001', '2025_002', DATE '2025-07-10', 24.10, 12500.00, 'PAID'),
    ('INV2025-003', 'CUS003', '2025_003', DATE '2025-08-07', 18.20, 22000.00, 'PARTIALLY_PAID'),

    ('INV2026-001', 'CUS002', '2026_001', DATE '2026-05-16', 20.80, 18000.00, 'PAID'),
    ('INV2026-002', 'CUS001', '2026_002', DATE '2026-06-10', 24.50, 15000.00, 'PARTIALLY_PAID'),
    ('INV2026-003', 'CUS005', '2026_003', DATE '2026-07-14', 18.40, 25000.00, 'APPROVED'),
    ('INV2026-004', 'CUS006', '2026_004', DATE '2026-12-12', 12.10, 19500.00, 'APPROVED'),
    ('INV2026-005', 'CUS004', '2026_005', DATE '2026-12-11', 20.90, 16000.00, 'APPROVED'),
    ('INV2026-006', 'CUS007', '2026_001', DATE '2026-05-16', 20.80, 14500.00, 'PARTIALLY_PAID'),
    ('INV2026-007', 'CUS002', '2026_001', DATE '2026-05-17', 20.85, 11000.00, 'CANCELLED'),
    ('INV2026-008', 'CUS001', '2026_002', DATE '2026-06-11', 24.50, 13500.00, 'APPROVED'),
    ('INV2026-009', 'CUS006', '2026_004', DATE '2026-12-13', 12.10, 9500.00, 'DRAFT')

) AS s (
    invoice_number,
    customer_code,
    voyage_code,
    invoice_date,
    exchange_rate,
    invoice_total,
    status
)
JOIN customers c
    ON c.customer_code = s.customer_code
JOIN voyages v
    ON v.voyage_code = s.voyage_code;

