-- LandTrack-DBMS | Phase 7 | Three Views
-- Run after Phase 6 schema.sql and sample_data.sql.

-- View 1: CurrentOwnership
-- Presents registered ownership shares with plot and Mauza details.
CREATE OR REPLACE VIEW CurrentOwnership AS
SELECT p.plot_id, p.khasra_number, m.mauza_name,
       per.person_id,
       per.first_name || ' ' || per.last_name AS owner_name,
       os.share_percent
FROM Plot p
JOIN Mauza m ON m.mauza_id = p.mauza_id
JOIN OwnershipShare os ON os.plot_id = p.plot_id
JOIN Person per ON per.person_id = os.person_id;

-- View 2: PendingMutations
-- Shows mutations currently waiting for processing.
CREATE OR REPLACE VIEW PendingMutations AS
SELECT mu.mutation_id, p.khasra_number, mt.type_name,
       mu.submitted_at, mu.mutation_status, mu.remarks
FROM Mutation mu
JOIN Plot p ON p.plot_id = mu.plot_id
JOIN MutationType mt ON mt.mutation_type_id = mu.mutation_type_id
WHERE mu.mutation_status = 'Pending';

-- View 3: PlotTaxSummary
-- Summarizes assessed tax, outstanding balance and recorded payments.
CREATE OR REPLACE VIEW PlotTaxSummary AS
SELECT p.plot_id, p.khasra_number, a.assessment_year,
       a.total_amount, a.outstanding_balance,
       COALESCE(SUM(pay.payment_amount), 0) AS total_paid
FROM Plot p
JOIN LandTaxAssessment a ON a.plot_id = p.plot_id
LEFT JOIN LandTaxPayment pay ON pay.assessment_id = a.assessment_id
GROUP BY p.plot_id, p.khasra_number, a.assessment_id,
         a.assessment_year, a.total_amount, a.outstanding_balance;
