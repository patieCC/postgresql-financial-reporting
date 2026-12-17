-- =====================================================
-- Project: PostgreSQL Financial Reporting
-- Description: Fictional export voyage data
-- =====================================================

INSERT INTO voyages (
    voyage_code,
    vessel_name,
    season_year,
    port_of_loading,
    port_of_discharge,
    estimated_departure_date,
    actual_departure_date,
    estimated_arrival_date,
    actual_arrival_date,
    status
)
VALUES
    ('2025_001', 'Ocean Horizon', 2025,
     'Cape Town', 'Rotterdam',
     '2025-06-01', '2025-06-02',
     '2025-06-20', '2025-06-22', 'ARRIVED'),

    ('2025_002', 'Atlantic Pearl', 2025,
     'Durban', 'London Gateway',
     '2025-07-10', '2025-07-10',
     '2025-07-30', '2025-07-30', 'ARRIVED'),

    ('2025_003', 'Pacific Star', 2025,
     'Cape Town', 'New York',
     '2025-08-05', '2025-08-07',
     '2025-08-28', '2025-08-30', 'ARRIVED'),

    ('2026_001', 'Ocean Horizon', 2026,
     'Cape Town', 'Rotterdam',
     '2026-05-15', '2026-05-16',
     '2026-06-03', '2026-06-05', 'ARRIVED'),

    ('2026_002', 'Atlantic Pearl', 2026,
     'Durban', 'London Gateway',
     '2026-06-10', '2026-06-10',
     '2026-06-30', '2026-07-01', 'ARRIVED'),

    ('2026_003', 'Desert Voyager', 2026,
     'Durban', 'Jebel Ali',
     '2026-07-12', '2026-07-14',
     '2026-07-28', '2026-07-30', 'ARRIVED'),

    ('2026_004', 'Southern Explorer', 2026,
     'Cape Town', 'Sydney',
     '2026-12-10', '2026-12-12',
     '2027-01-05', NULL, 'DEPARTED'),

    ('2026_005', 'Northern Spirit', 2026,
     'Cape Town', 'Hamburg',
     '2026-12-11', '2026-12-11',
     '2026-12-30', NULL, 'DEPARTED'),

    ('2027_001', 'Pacific Star', 2027,
     'Cape Town', 'New York',
     '2027-01-15', NULL,
     '2027-02-05', NULL, 'PLANNED'),

    ('2027_002', 'Ocean Horizon', 2027,
     'Durban', 'Rotterdam',
     '2027-02-10', NULL,
     '2027-03-02', NULL, 'CANCELLED');
