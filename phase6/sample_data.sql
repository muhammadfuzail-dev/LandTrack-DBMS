-- LandTrack Lite | Phase 6 | Small, readable demonstration dataset
-- Run after schema.sql. IDs are generated in insertion order in a fresh database.

INSERT INTO district (district_name) VALUES
('Lahore'), ('Kasur');

INSERT INTO tehsil (district_id, tehsil_name) VALUES
(1, 'Model Town'), (1, 'Raiwind'), (2, 'Kasur');

INSERT INTO mauza (tehsil_id, mauza_name, hadbast_no) VALUES
(1, 'Mauza Green', '101'), (1, 'Mauza Canal', '102'),
(2, 'Mauza Raiwind', '201'), (3, 'Mauza Kasur', '301');

INSERT INTO land_class (class_name, description) VALUES
('Agricultural', 'Land used for farming'),
('Residential', 'Land used for housing'),
('Commercial', 'Land used for business');

INSERT INTO person (cnic, full_name, phone, email) VALUES
('35202-1000001-1', 'Ali Raza', '03001234567', 'ali@example.com'),
('35202-1000002-2', 'Sara Ahmed', '03011234567', 'sara@example.com'),
('35202-1000003-3', 'Usman Khan', '03021234567', 'usman@example.com'),
('35202-1000004-4', 'Ayesha Noor', '03031234567', 'ayesha@example.com'),
('35202-1000005-5', 'Bilal Hussain', '03041234567', 'bilal@example.com'),
('35202-1000006-6', 'Hina Malik', '03051234567', 'hina@example.com');

INSERT INTO revenue_officer (officer_name, designation, mauza_id) VALUES
('Imran Akhtar', 'Patwari', 1),
('Naveed Iqbal', 'Girdawar', 1),
('Sana Tariq', 'Tehsildar', 3);

INSERT INTO plot (mauza_id, land_class_id, khasra_no, area_kanal) VALUES
(1, 1, 'K-101', 10.00),
(1, 2, 'K-102', 5.00),
(1, 1, 'K-103', 8.50),
(2, 2, 'K-201', 4.00),
(3, 1, 'K-301', 12.00),
(4, 3, 'K-401', 3.00),
(4, 2, 'K-402', 6.00);

INSERT INTO ownership_share (plot_id, person_id, share_percent) VALUES
(1, 1, 100.00),
(2, 2, 60.00), (2, 3, 40.00),
(3, 4, 100.00),
(4, 5, 100.00),
(5, 1, 50.00), (5, 6, 50.00),
(6, 2, 100.00),
(7, 3, 100.00);

INSERT INTO mutation_type (type_name, description) VALUES
('Sale', 'Ownership transfer through sale'),
('Inheritance', 'Ownership transfer through inheritance'),
('Gift', 'Ownership transfer as a gift'),
('Partition', 'Division of jointly held land');

INSERT INTO mutation
(plot_id, mutation_type_id, applicant_id, from_person_id, to_person_id, officer_id, requested_share, application_date, status, remarks)
VALUES
(1, 1, 1, 1, 2, 1, 25.00, '2026-11-10', 'Pending', 'Sale share application'),
(2, 2, 3, 2, 3, 2, 20.00, '2026-11-12', 'In Progress', 'Inheritance-related update'),
(3, 3, 4, 4, 5, 1, 30.00, '2026-11-15', 'Approved', 'Gift transfer approved'),
(5, 1, 6, 1, 6, 3, 10.00, '2026-11-18', 'Rejected', 'Supporting information incomplete');

INSERT INTO mutation_document (mutation_id, document_type, reference_no, verification_status) VALUES
(1, 'Sale Deed', 'SD-001', 'Pending'),
(1, 'CNIC Copy', 'CNIC-001', 'Verified'),
(2, 'Death Certificate', 'DC-002', 'Verified'),
(3, 'Gift Deed', 'GD-003', 'Verified'),
(4, 'Ownership Proof', 'OP-004', 'Rejected');

INSERT INTO mutation_stage (mutation_id, stage_name, stage_status, officer_id, stage_date) VALUES
(1, 'Application Submitted', 'Completed', 1, '2026-11-10'),
(1, 'Document Verification', 'In Progress', 2, '2026-11-11'),
(2, 'Initial Review', 'Completed', 1, '2026-11-12'),
(2, 'Officer Review', 'In Progress', 2, '2026-11-13'),
(3, 'Final Approval', 'Completed', 3, '2026-11-16');

INSERT INTO objection (mutation_id, filed_by, reason, status, filed_on) VALUES
(1, 3, 'Applicant share requires clarification', 'Open', '2026-11-11'),
(4, 1, 'Disagreement about submitted ownership details', 'Resolved', '2026-11-19');

INSERT INTO tax_assessment (plot_id, tax_year, assessed_amount) VALUES
(1, 2026, 12000), (2, 2026, 8000), (3, 2026, 9500),
(4, 2026, 6000), (5, 2026, 15000), (6, 2026, 5000), (7, 2026, 7000);

INSERT INTO tax_payment (assessment_id, receipt_no, payment_date, amount) VALUES
(1, 'RC-1001', '2026-11-20', 5000),
(1, 'RC-1002', '2026-11-25', 3000),
(2, 'RC-1003', '2026-11-22', 8000),
(5, 'RC-1004', '2026-11-27', 15000);
