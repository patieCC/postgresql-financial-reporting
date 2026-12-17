-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional customer credit notes
-- Credit amounts are positive and deducted from invoices
-- =====================================================

INSERT INTO credit_notes (
    credit_note_number,
    original_invoice_id,
    credit_note_date,
    credit_type,
    credit_amount,
    reason,
    status
)
SELECT
    s.credit_note_number,
    i.invoice_id,
    s.credit_note_date,
    s.credit_type,
    s.credit_amount,
    s.reason,
    s.status
FROM (
    VALUES
    ('CN2025-001', 'INV2025-001', DATE '2025-06-25',
     'QUALITY_CLAIM', 1500.00,
     'Customer reported damaged fruit upon arrival', 'APPROVED'),

    ('CN2026-001', 'INV2026-001', DATE '2026-06-08',
     'PRICE_ADJUSTMENT', 2000.00,
     'Agreed adjustment to original selling price', 'APPROVED'),

    ('CN2026-002', 'INV2026-002', DATE '2026-07-05',
     'RETURN_TO_STOCK', 3000.00,
     'Partial shipment returned to stock', 'APPROVED'),

    ('CN2026-003', 'INV2026-002', DATE '2026-07-10',
     'QUALITY_CLAIM', 500.00,
     'Additional quality claim', 'APPROVED'),

    ('CN2026-004', 'INV2026-003', DATE '2026-08-05',
     'QUANTITY_ADJUSTMENT', 1250.00,
     'Quantity discrepancy reported by customer', 'APPROVED'),

    ('CN2026-005', 'INV2026-003', DATE '2026-08-10',
     'PRICE_ADJUSTMENT', 750.00,
     'Proposed price adjustment awaiting approval', 'DRAFT'),

    ('CN2026-006', 'INV2026-006', DATE '2026-06-15',
     'QUALITY_CLAIM', 1000.00,
     'Quality claim subsequently withdrawn', 'CANCELLED'),

    ('CN2026-007', 'INV2026-008', DATE '2026-07-15',
     'RETURN_TO_STOCK', 2500.00,
     'Partial consignment returned to stock', 'APPROVED')

) AS s (
    credit_note_number,
    invoice_number,
    credit_note_date,
    credit_type,
    credit_amount,
    reason,
    status
)
JOIN invoices i
    ON i.invoice_number = s.invoice_number;