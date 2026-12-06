-- ==========================================
-- Sample Data Generation (Phase 6)
-- ==========================================

-- 1. Base Tables (Manual Data for realism)
INSERT INTO District (district_name, district_code) VALUES 
('Lahore', 'LHR'), ('Faisalabad', 'FSD'), ('Multan', 'MUL'), ('Rawalpindi', 'RWP'), ('Gujranwala', 'GRW');

INSERT INTO Tehsil (district_id, tehsil_name, tehsil_code) VALUES 
(1, 'Model Town', 'LHR-MT'), (1, 'Shalimar', 'LHR-SM'), (2, 'Faisalabad City', 'FSD-C'), 
(3, 'Multan City', 'MUL-C'), (4, 'Rawalpindi City', 'RWP-C');

INSERT INTO Mauza (tehsil_id, mauza_name, hadbast_number) VALUES 
(1, 'Mauza A', '101'), (1, 'Mauza B', '102'), (2, 'Mauza C', '103'), 
(3, 'Mauza D', '104'), (4, 'Mauza E', '105'), (5, 'Mauza F', '106');

INSERT INTO LandClass (class_name, description) VALUES 
('Agricultural', 'Farming land'), ('Residential', 'Housing plots'), 
('Commercial', 'Business use'), ('Industrial', 'Factories');

INSERT INTO MutationType (type_name, description) VALUES 
('Sale', 'Sale deed'), ('Inheritance', 'Intiqal via death'), ('Gift', 'Hiba'), ('Partition', 'Division');

-- Generate 50 Persons
INSERT INTO Person (cnic, first_name, last_name, date_of_birth, email)
SELECT 
    '35201-' || LPAD(i::text, 7, '0') || '-' || (i % 9 + 1),
    'FirstName_' || i,
    'LastName_' || i,
    '1980-01-01'::date + (i * 100 || ' days')::interval,
    'person' || i || '@example.com'
FROM generate_series(1, 50) AS i;

-- Generate 30 Revenue Officers
INSERT INTO RevenueOfficer (person_id, officer_number, officer_type, is_active)
SELECT 
    i, 
    'OFF-' || LPAD(i::text, 4, '0'), 
    CASE WHEN i % 3 = 0 THEN 'Tehsildar' WHEN i % 3 = 1 THEN 'Patwari' ELSE 'Sub-Registrar' END,
    TRUE
FROM generate_series(1, 30) AS i;

-- Generate 500 Plots (Largest Table)
INSERT INTO Plot (mauza_id, land_class_id, khasra_number, area, unit)
SELECT 
    (i % 6) + 1, 
    (i % 4) + 1, 
    'K-' || LPAD(i::text, 5, '0'), 
    (i % 50) + 1.5, 
    'Kanal'
FROM generate_series(1, 500) AS i;

-- Generate 500 Ownership Shares (1 owner per plot for simplicity)
INSERT INTO OwnershipShare (plot_id, person_id, share_percent)
SELECT 
    i, 
    (i % 50) + 1, 
    100.00 
FROM generate_series(1, 500) AS i;

-- Generate 100 Mutations
INSERT INTO Mutation (mutation_type_id, plot_id, applicant_person_id, sub_tehsildar_officer_id, mutation_status)
SELECT 
    (i % 4) + 1, 
    (i % 500) + 1, 
    (i % 50) + 1, 
    (i % 10) + 1, 
    CASE WHEN i % 3 = 0 THEN 'Approved' WHEN i % 3 = 1 THEN 'Pending' ELSE 'In Progress' END
FROM generate_series(1, 100) AS i;

-- Generate Tax Assessments for all 500 plots
INSERT INTO LandTaxAssessment (plot_id, assessment_year, total_amount, outstanding_balance, assessment_status)
SELECT 
    i, 
    2024, 
    (i % 1000) + 100, 
    (i % 1000) + 100, 
    'Unpaid'
FROM generate_series(1, 500) AS i;
