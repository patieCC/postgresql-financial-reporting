-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional customer payments
-- Payment amounts are in the original invoice currency
-- =====================================================

INSERT INTO payments (
    payment_reference,
    invoice_id,
    payment_date,
    payment_amount,
    payment_method,
    status,
    remarks
)
SELECT
    s.payment_reference,
    i.invoice_id,
    s.payment_date,
    s.payment_amount,
    s.payment_method,
    s.status,
    s.remarks
FROM (
    VALUES
    ('PAY2025-001', 'INV2025-001', DATE '2025-07-10',
     13500.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Full settlement after credit note'),

    ('PAY2025-002', 'INV2025-002', DATE '2025-08-05',
     12500.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Full invoice settlement'),

    ('PAY2025-003', 'INV2025-003', DATE '2025-09-15',
     10000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Partial payment'),

    ('PAY2026-001', 'INV2026-001', DATE '2026-06-20',
     10000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'First instalment'),

    ('PAY2026-002', 'INV2026-001', DATE '2026-06-25',
     6000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Final settlement after credit note'),

    ('PAY2026-003', 'INV2026-002', DATE '2026-07-15',
     5000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'First partial payment'),

    ('PAY2026-004', 'INV2026-002', DATE '2026-07-25',
     3000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Second partial payment'),

    ('PAY2026-005', 'INV2026-003', DATE '2026-08-20',
     5000.00, 'BANK_TRANSFER', 'REVERSED',
     'Payment reversed due to bank processing error'),

    ('PAY2026-006', 'INV2026-006', DATE '2026-06-30',
     7000.00, 'BANK_TRANSFER', 'CONFIRMED',
     'Partial invoice settlement'),

    ('PAY2026-007', 'INV2026-008', DATE '2026-08-01',
     4000.00, 'BANK_TRANSFER', 'PENDING',
     'Awaiting bank confirmation')

) AS s (
    payment_reference,
    invoice_number,
    payment_date,
    payment_amount,
    payment_method,
    status,
    remarks
)
JOIN invoices i
    ON i.invoice_number = s.invoice_number;