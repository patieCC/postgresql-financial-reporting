-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional international customer data
-- =====================================================

INSERT INTO customers (
    customer_code,
    customer_name,
    country,
    currency_code,
    payment_terms_days,
    is_active
)
VALUES
    ('CUS001', 'Greenfield Produce Ltd', 'United Kingdom', 'GBP', 30, TRUE),
    ('CUS002', 'Fresh Harvest Europe BV', 'Netherlands', 'EUR', 45, TRUE),
    ('CUS003', 'Pacific Fruit Imports', 'United States', 'USD', 60, TRUE),
    ('CUS004', 'Golden Orchard Trading', 'Germany', 'EUR', 30, TRUE),
    ('CUS005', 'Desert Fresh Trading', 'United Arab Emirates', 'USD', 45, TRUE),
    ('CUS006', 'Southern Cross Produce', 'Australia', 'AUD', 30, TRUE),
    ('CUS007', 'Nordic Fresh Markets', 'Sweden', 'EUR', 60, TRUE),
    ('CUS008', 'Maple Leaf Fruit Imports', 'Canada', 'CAD', 45, TRUE),
    ('CUS009', 'Cape Fresh Distributors', 'South Africa', 'ZAR', 30, TRUE),
    ('CUS010', 'Sunrise Produce Ltd', 'United Kingdom', 'GBP', 30, FALSE);
