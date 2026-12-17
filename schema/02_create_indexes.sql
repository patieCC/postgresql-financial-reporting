-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Indexes for financial reporting queries
-- =====================================================

-- 1. Invoice foreign key indexes

CREATE INDEX idx_invoices_customer_id
    ON invoices(customer_id);

CREATE INDEX idx_invoices_voyage_id
    ON invoices(voyage_id);


-- 2. Invoice date indexes

CREATE INDEX idx_invoices_invoice_date
    ON invoices(invoice_date);

CREATE INDEX idx_invoices_due_date
    ON invoices(due_date);


-- 3. Invoice items index

CREATE INDEX idx_invoice_items_invoice_id
    ON invoice_items(invoice_id);


-- 4. Credit notes indexes

CREATE INDEX idx_credit_notes_original_invoice_id
    ON credit_notes(original_invoice_id);

CREATE INDEX idx_credit_notes_date
    ON credit_notes(credit_note_date);


-- 5. Payments indexes

CREATE INDEX idx_payments_invoice_id
    ON payments(invoice_id);

CREATE INDEX idx_payments_date
    ON payments(payment_date);


-- 6. Voyage season index

CREATE INDEX idx_voyages_season_year
    ON voyages(season_year);