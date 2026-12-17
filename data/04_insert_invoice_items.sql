-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional invoice line items
-- Includes intentional discrepancies for reconciliation
-- =====================================================

INSERT INTO invoice_items (
    invoice_id,
    commodity_code,
    variety_code,
    pack_code,
    grade,
    carton_quantity,
    nett_weight_kg,
    unit_price,
    price_basis
)
SELECT
    i.invoice_id,
    s.commodity_code,
    s.variety_code,
    s.pack_code,
    s.grade,
    s.carton_quantity,
    s.nett_weight_kg,
    s.unit_price,
    s.price_basis
FROM (
    VALUES
    ('INV2025-001', 'CITRUS', 'NAVEL', 'CT15', 'CLASS1', 600, 9000, 15.00, 'CARTON'),
    ('INV2025-001', 'CITRUS', 'VALENCIA', 'CT15', 'CLASS1', 400, 6000, 15.00, 'CARTON'),

    ('INV2025-002', 'CITRUS', 'LEMON', 'CT15', 'CLASS1', 500, 7500, 25.00, 'CARTON'),

    ('INV2025-003', 'GRAPES', 'CRIMSON', 'CT5', 'CLASS1', 2000, 10000, 2.20, 'KG'),

    ('INV2026-001', 'CITRUS', 'NAVEL', 'CT15', 'CLASS1', 800, 12000, 15.00, 'CARTON'),
    ('INV2026-001', 'CITRUS', 'VALENCIA', 'CT15', 'CLASS1', 400, 6000, 15.00, 'CARTON'),

    ('INV2026-002', 'CITRUS', 'NAVEL', 'CT15', 'CLASS1', 600, 9000, 15.00, 'CARTON'),
    ('INV2026-002', 'CITRUS', 'LEMON', 'CT15', 'CLASS1', 400, 6000, 15.00, 'CARTON'),

    ('INV2026-003', 'GRAPES', 'THOMPSON', 'CT5', 'CLASS1', 2000, 10000, 2.50, 'KG'),

    ('INV2026-004', 'APPLES', 'GALA', 'CT18', 'CLASS1', 1000, 18000, 19.50, 'CARTON'),

    ('INV2026-005', 'APPLES', 'FUJI', 'CT18', 'CLASS1', 1000, 18000, 15.50, 'CARTON'),

    ('INV2026-006', 'CITRUS', 'NAVEL', 'CT15', 'CLASS1', 500, 7500, 20.00, 'CARTON'),
    ('INV2026-006', 'CITRUS', 'LEMON', 'CT15', 'CLASS1', 300, 4500, 15.00, 'CARTON'),

    ('INV2026-007', 'CITRUS', 'VALENCIA', 'CT15', 'CLASS1', 500, 7500, 22.00, 'CARTON'),

    ('INV2026-008', 'CITRUS', 'NAVEL', 'CT15', 'CLASS1', 700, 10500, 20.00, 'CARTON'),

    ('INV2026-009', 'APPLES', 'GALA', 'CT18', 'CLASS1', 500, 9000, 19.00, 'CARTON')

) AS s (
    invoice_number,
    commodity_code,
    variety_code,
    pack_code,
    grade,
    carton_quantity,
    nett_weight_kg,
    unit_price,
    price_basis
)
JOIN invoices i
    ON i.invoice_number = s.invoice_number;

 