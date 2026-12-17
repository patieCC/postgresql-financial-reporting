-- Project: PostgreSQL Financial Reporting
-- Description: Database schema for a fictional export company
-- Database: financial_reporting

-- =====================================================
-- 1. CUSTOMERS
-- =====================================================

CREATE TABLE customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_code VARCHAR(20) NOT NULL UNIQUE,
    customer_name VARCHAR(150) NOT NULL,
    country VARCHAR(100) NOT NULL,
    currency_code VARCHAR(3) NOT NULL,
    payment_terms_days INTEGER NOT NULL DEFAULT 30,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_payment_terms
        CHECK (payment_terms_days >= 0),

    CONSTRAINT chk_customer_currency
        CHECK (currency_code ~ '^[A-Z]{3}$')
);

-- =====================================================
-- 2. VOYAGES
-- =====================================================

CREATE TABLE voyages (
    voyage_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    voyage_code VARCHAR(30) NOT NULL UNIQUE,
    vessel_name VARCHAR(150) NOT NULL,
    season_year INTEGER NOT NULL,
    port_of_loading VARCHAR(100) NOT NULL,
    port_of_discharge VARCHAR(100) NOT NULL,
    estimated_departure_date DATE NOT NULL,
    actual_departure_date DATE,
    estimated_arrival_date DATE,
    actual_arrival_date DATE,
    status VARCHAR(20) NOT NULL DEFAULT 'PLANNED',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_voyage_status
        CHECK (status IN (
            'PLANNED',
            'DEPARTED',
            'ARRIVED',
            'CANCELLED'
        )),

    CONSTRAINT chk_season_year
        CHECK (season_year >= 2000),

    CONSTRAINT chk_estimated_arrival
        CHECK (estimated_arrival_date >= estimated_departure_date),

    CONSTRAINT chk_actual_arrival
        CHECK (actual_arrival_date >= actual_departure_date)
);

-- =====================================================
-- 3. INVOICES
-- =====================================================

CREATE TABLE invoices (
    invoice_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_number VARCHAR(30) NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL,
    voyage_id INTEGER NOT NULL,
    invoice_date DATE NOT NULL,
    due_date DATE NOT NULL,
    currency_code VARCHAR(3) NOT NULL,
    exchange_rate NUMERIC(12,6) NOT NULL DEFAULT 1,
    invoice_total NUMERIC(15,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_invoice_customer
        FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id),

    CONSTRAINT fk_invoice_voyage
        FOREIGN KEY (voyage_id)
        REFERENCES voyages(voyage_id),

    CONSTRAINT chk_invoice_total
        CHECK (invoice_total >= 0),

    CONSTRAINT chk_exchange_rate
        CHECK (exchange_rate > 0),

    CONSTRAINT chk_invoice_due_date
        CHECK (due_date >= invoice_date),

    CONSTRAINT chk_invoice_currency
        CHECK (currency_code ~ '^[A-Z]{3}$'),

    CONSTRAINT chk_invoice_status
        CHECK (status IN (
            'DRAFT',
            'APPROVED',
            'PARTIALLY_PAID',
            'PAID',
            'CANCELLED'
        ))
);

-- =====================================================
-- 4. INVOICE ITEMS
-- =====================================================

CREATE TABLE invoice_items (
    invoice_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    invoice_id INTEGER NOT NULL,
    commodity_code VARCHAR(20) NOT NULL,
    variety_code VARCHAR(30) NOT NULL,
    pack_code VARCHAR(20) NOT NULL,
    grade VARCHAR(20),
    carton_quantity INTEGER NOT NULL,
    nett_weight_kg NUMERIC(12,3) NOT NULL,
    unit_price NUMERIC(12,4) NOT NULL,
    price_basis VARCHAR(10) NOT NULL DEFAULT 'CARTON',

    line_total NUMERIC(15,2) GENERATED ALWAYS AS (
        ROUND(
            CASE
                WHEN price_basis = 'KG'
                    THEN nett_weight_kg * unit_price
                ELSE carton_quantity * unit_price
            END, 2
        )
    ) STORED,

    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_invoice_item_invoice
        FOREIGN KEY (invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT chk_carton_quantity
        CHECK (carton_quantity > 0),

    CONSTRAINT chk_nett_weight
        CHECK (nett_weight_kg > 0),

    CONSTRAINT chk_unit_price
        CHECK (unit_price >= 0),

    CONSTRAINT chk_price_basis
        CHECK (price_basis IN ('CARTON', 'KG'))
);
-- =====================================================
-- 5. CREDIT NOTES
-- =====================================================

CREATE TABLE credit_notes (
    credit_note_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    credit_note_number VARCHAR(30) NOT NULL UNIQUE,
    original_invoice_id INTEGER NOT NULL,
    credit_note_date DATE NOT NULL,
    credit_type VARCHAR(30) NOT NULL,
    credit_amount NUMERIC(15,2) NOT NULL,
    reason TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_credit_note_invoice
        FOREIGN KEY (original_invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT chk_credit_amount
        CHECK (credit_amount > 0),

    CONSTRAINT chk_credit_type
        CHECK (credit_type IN (
            'RETURN_TO_STOCK',
            'PRICE_ADJUSTMENT',
            'QUALITY_CLAIM',
            'QUANTITY_ADJUSTMENT',
            'OTHER'
        )),

    CONSTRAINT chk_credit_note_status
        CHECK (status IN (
            'DRAFT',
            'APPROVED',
            'CANCELLED'
        ))
);

-- =====================================================
-- 5. CREDIT NOTES
-- =====================================================

CREATE TABLE credit_notes (
    credit_note_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    credit_note_number VARCHAR(30) NOT NULL UNIQUE,
    original_invoice_id INTEGER NOT NULL,
    credit_note_date DATE NOT NULL,
    credit_type VARCHAR(30) NOT NULL,
    credit_amount NUMERIC(15,2) NOT NULL,
    reason TEXT NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'DRAFT',
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_credit_note_invoice
        FOREIGN KEY (original_invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT chk_credit_amount
        CHECK (credit_amount > 0),

    CONSTRAINT chk_credit_type
        CHECK (credit_type IN (
            'RETURN_TO_STOCK',
            'PRICE_ADJUSTMENT',
            'QUALITY_CLAIM',
            'QUANTITY_ADJUSTMENT',
            'OTHER'
        )),

    CONSTRAINT chk_credit_note_status
        CHECK (status IN (
            'DRAFT',
            'APPROVED',
            'CANCELLED'
        ))

        
);

-- =====================================================
-- 6. PAYMENTS
-- =====================================================

CREATE TABLE payments (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    payment_reference VARCHAR(50) NOT NULL UNIQUE,
    invoice_id INTEGER NOT NULL,
    payment_date DATE NOT NULL,
    payment_amount NUMERIC(15,2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    remarks TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_payment_invoice
        FOREIGN KEY (invoice_id)
        REFERENCES invoices(invoice_id),

    CONSTRAINT chk_payment_amount
        CHECK (payment_amount > 0),

    CONSTRAINT chk_payment_method
        CHECK (payment_method IN (
            'BANK_TRANSFER',
            'CREDIT_CARD',
            'CHEQUE',
            'OTHER'
        )),

    CONSTRAINT chk_payment_status
        CHECK (status IN (
            'PENDING',
            'CONFIRMED',
            'REVERSED'
        ))
);
