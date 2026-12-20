-- View 1: ownership report.
CREATE OR REPLACE VIEW current_ownership AS
SELECT p.plot_id, p.khasra_no, mz.mauza_name, pe.full_name AS owner_name,
       os.share_percent
FROM ownership_share os
JOIN plot p ON p.plot_id = os.plot_id
JOIN mauza mz ON mz.mauza_id = p.mauza_id
JOIN person pe ON pe.person_id = os.person_id;

-- View 2: pending workflow report.
CREATE OR REPLACE VIEW pending_mutations AS
SELECT mu.mutation_id, p.khasra_no, mt.type_name,
       applicant.full_name AS applicant_name, mu.application_date, mu.status
FROM mutation mu
JOIN plot p ON p.plot_id = mu.plot_id
JOIN mutation_type mt ON mt.mutation_type_id = mu.mutation_type_id
JOIN person applicant ON applicant.person_id = mu.applicant_id
WHERE mu.status IN ('Pending', 'In Progress');

-- View 3: limited directory for read-only users. It deliberately excludes CNIC,
-- phone and email. A restricted database role should be granted SELECT on this
-- view and denied direct SELECT on the Person table (see Phase 8 security plan).
CREATE OR REPLACE VIEW public_plot_directory AS
SELECT p.plot_id, p.khasra_no, p.area_kanal, mz.mauza_name, lc.class_name
FROM plot p
JOIN mauza mz ON mz.mauza_id = p.mauza_id
JOIN land_class lc ON lc.land_class_id = p.land_class_id;

-- Additional reporting view: derive tax balance rather than storing it twice.
CREATE OR REPLACE VIEW plot_tax_summary AS
SELECT p.plot_id, p.khasra_no, ta.tax_year, ta.assessed_amount,
       COALESCE(SUM(tp.amount), 0) AS total_paid,
       ta.assessed_amount - COALESCE(SUM(tp.amount), 0) AS remaining_balance
FROM tax_assessment ta
JOIN plot p ON p.plot_id = ta.plot_id
LEFT JOIN tax_payment tp ON tp.assessment_id = ta.assessment_id
GROUP BY p.plot_id, p.khasra_no, ta.tax_year, ta.assessed_amount;
