-- LandTrack | Phase 7 | 20 queries for the simplified 15-table schema
-- Execute after phase6/schema.sql and phase6/sample_data.sql.

-- Q1. Show plots with their Mauza, Tehsil and District (multi-table JOIN).
SELECT p.plot_id, p.khasra_no, p.area_kanal, mz.mauza_name, t.tehsil_name, d.district_name
FROM plot p
JOIN mauza mz ON mz.mauza_id = p.mauza_id
JOIN tehsil t ON t.tehsil_id = mz.tehsil_id
JOIN district d ON d.district_id = t.district_id
ORDER BY p.plot_id;

-- Q2. Show each owner and their share in each plot.
SELECT p.khasra_no, pe.full_name, os.share_percent
FROM ownership_share os
JOIN plot p ON p.plot_id = os.plot_id
JOIN person pe ON pe.person_id = os.person_id
ORDER BY p.khasra_no, pe.full_name;

-- Q3. Show mutation applications with plot, type and applicant.
SELECT mu.mutation_id, p.khasra_no, mt.type_name, pe.full_name AS applicant, mu.status
FROM mutation mu
JOIN plot p ON p.plot_id = mu.plot_id
JOIN mutation_type mt ON mt.mutation_type_id = mu.mutation_type_id
JOIN person pe ON pe.person_id = mu.applicant_id
ORDER BY mu.mutation_id;

-- Q4. Show all revenue officers, including officers with no mutation assigned (OUTER JOIN).
SELECT ro.officer_id, ro.officer_name, mz.mauza_name, mu.mutation_id
FROM revenue_officer ro
JOIN mauza mz ON mz.mauza_id = ro.mauza_id
LEFT JOIN mutation mu ON mu.officer_id = ro.officer_id
ORDER BY ro.officer_id, mu.mutation_id;

-- Q5. Find plots that have no mutation application.
SELECT p.plot_id, p.khasra_no
FROM plot p
LEFT JOIN mutation mu ON mu.plot_id = p.plot_id
WHERE mu.mutation_id IS NULL;

-- Q6. Count plots in each Mauza, including Mauzas with no plots (GROUP BY).
SELECT mz.mauza_id, mz.mauza_name, COUNT(p.plot_id) AS plot_count
FROM mauza mz
LEFT JOIN plot p ON p.mauza_id = mz.mauza_id
GROUP BY mz.mauza_id, mz.mauza_name
ORDER BY mz.mauza_name;

-- Q7. Find officers handling at least one mutation (GROUP BY + HAVING).
SELECT ro.officer_id, ro.officer_name, COUNT(mu.mutation_id) AS mutation_count
FROM revenue_officer ro
LEFT JOIN mutation mu ON mu.officer_id = ro.officer_id
GROUP BY ro.officer_id, ro.officer_name
HAVING COUNT(mu.mutation_id) >= 1
ORDER BY mutation_count DESC;

-- Q8. Find Mauzas with total registered land area greater than 10 kanal (GROUP BY + HAVING).
SELECT mz.mauza_name, SUM(p.area_kanal) AS total_area_kanal
FROM mauza mz
JOIN plot p ON p.mauza_id = mz.mauza_id
GROUP BY mz.mauza_id, mz.mauza_name
HAVING SUM(p.area_kanal) > 10
ORDER BY total_area_kanal DESC;

-- Q9. Find people who own at least one plot (IN subquery).
SELECT person_id, full_name
FROM person
WHERE person_id IN (SELECT person_id FROM ownership_share)
ORDER BY full_name;

-- Q10. Find the largest plot(s) (scalar subquery).
SELECT plot_id, khasra_no, area_kanal
FROM plot
WHERE area_kanal = (SELECT MAX(area_kanal) FROM plot);

-- Q11. Find owners whose share is greater than the average share on the same plot (correlated subquery).
SELECT pe.full_name, p.khasra_no, os.share_percent
FROM ownership_share os
JOIN person pe ON pe.person_id = os.person_id
JOIN plot p ON p.plot_id = os.plot_id
WHERE os.share_percent > (
    SELECT AVG(os2.share_percent)
    FROM ownership_share os2
    WHERE os2.plot_id = os.plot_id
);

-- Q12. Rank plots by area within each Mauza (window function).
SELECT mz.mauza_name, p.khasra_no, p.area_kanal,
       RANK() OVER (PARTITION BY mz.mauza_id ORDER BY p.area_kanal DESC) AS area_rank
FROM plot p
JOIN mauza mz ON mz.mauza_id = p.mauza_id
ORDER BY mz.mauza_name, area_rank;

-- Q13. Use a CTE to summarize paid amount for every tax assessment.
WITH payment_totals AS (
    SELECT assessment_id, SUM(amount) AS total_paid
    FROM tax_payment
    GROUP BY assessment_id
)
SELECT ta.assessment_id, p.khasra_no, ta.assessed_amount,
       COALESCE(pt.total_paid, 0) AS total_paid,
       ta.assessed_amount - COALESCE(pt.total_paid, 0) AS remaining_balance
FROM tax_assessment ta
JOIN plot p ON p.plot_id = ta.plot_id
LEFT JOIN payment_totals pt ON pt.assessment_id = ta.assessment_id
ORDER BY ta.assessment_id;

-- Q14. UNION: people who are owners or mutation applicants.
SELECT person_id, 'Owner' AS role
FROM ownership_share
UNION
SELECT applicant_id, 'Applicant' AS role
FROM mutation
ORDER BY person_id, role;

-- Q15. EXCEPT: people who own plots but have never submitted a mutation.
SELECT person_id FROM ownership_share
EXCEPT
SELECT applicant_id FROM mutation
ORDER BY person_id;

-- Q16. List pending and in-progress mutations with age in days.
SELECT mutation_id, application_date, status,
       CURRENT_DATE - application_date AS days_open
FROM mutation
WHERE status IN ('Pending', 'In Progress')
ORDER BY days_open DESC;

-- Q17. Show objections with applicant, mutation and plot details.
SELECT o.objection_id, o.reason, o.status, pe.full_name AS filed_by,
       mu.mutation_id, p.khasra_no
FROM objection o
JOIN person pe ON pe.person_id = o.filed_by
JOIN mutation mu ON mu.mutation_id = o.mutation_id
JOIN plot p ON p.plot_id = mu.plot_id
ORDER BY o.objection_id;

-- Q18. Calculate total tax payments by District.
SELECT d.district_name, COALESCE(SUM(tp.amount), 0) AS total_collected
FROM district d
LEFT JOIN tehsil t ON t.district_id = d.district_id
LEFT JOIN mauza mz ON mz.tehsil_id = t.tehsil_id
LEFT JOIN plot p ON p.mauza_id = mz.mauza_id
LEFT JOIN tax_assessment ta ON ta.plot_id = p.plot_id
LEFT JOIN tax_payment tp ON tp.assessment_id = ta.assessment_id
GROUP BY d.district_id, d.district_name
ORDER BY d.district_name;

-- Q19. List officers who have completed at least one mutation stage.
SELECT DISTINCT ro.officer_id, ro.officer_name
FROM revenue_officer ro
JOIN mutation_stage ms ON ms.officer_id = ro.officer_id
WHERE ms.stage_status = 'Completed'
ORDER BY ro.officer_id;

-- Q20. Show all mutations and their documents, including mutations with no documents (OUTER JOIN).
SELECT mu.mutation_id, p.khasra_no, md.document_type, md.reference_no, md.verification_status
FROM mutation mu
JOIN plot p ON p.plot_id = mu.plot_id
LEFT JOIN mutation_document md ON md.mutation_id = mu.mutation_id
ORDER BY mu.mutation_id, md.document_id;
