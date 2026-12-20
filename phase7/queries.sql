-- LandTrack-DBMS | Phase 7 | 20 SQL Queries
-- PostgreSQL
-- Run this file after Phase 6 schema.sql and sample_data.sql.
-- Query outputs depend on the data currently loaded in your database.

-- Q1. Plots with Mauza, Tehsil and District.
SELECT p.plot_id, p.khasra_number, p.area, m.mauza_name,
       t.tehsil_name, d.district_name
FROM Plot p
JOIN Mauza m ON p.mauza_id = m.mauza_id
JOIN Tehsil t ON m.tehsil_id = t.tehsil_id
JOIN District d ON t.district_id = d.district_id
ORDER BY p.plot_id
LIMIT 10;

-- Q2. Ownership shares with owner and plot details.
SELECT os.share_id, per.first_name, per.last_name,
       p.khasra_number, os.share_percent
FROM OwnershipShare os
JOIN Person per ON os.person_id = per.person_id
JOIN Plot p ON os.plot_id = p.plot_id
ORDER BY os.share_id
LIMIT 10;

-- Q3. Mutations with applicant, plot and mutation type.
SELECT mu.mutation_id, p.khasra_number, mt.type_name,
       per.first_name || ' ' || per.last_name AS applicant,
       mu.mutation_status
FROM Mutation mu
JOIN Plot p ON mu.plot_id = p.plot_id
JOIN MutationType mt ON mu.mutation_type_id = mt.mutation_type_id
JOIN Person per ON mu.applicant_person_id = per.person_id
ORDER BY mu.mutation_id
LIMIT 10;

-- Q4. Revenue officers and their assigned Mauzas (including unassigned officers).
SELECT ro.officer_number, ro.officer_type, m.mauza_name,
       oa.authority_scope
FROM RevenueOfficer ro
LEFT JOIN OfficerAssignment oa ON ro.officer_id = oa.officer_id
LEFT JOIN Mauza m ON oa.mauza_id = m.mauza_id
ORDER BY ro.officer_id
LIMIT 10;

-- Q5. Plots that have never been inspected.
SELECT p.plot_id, p.khasra_number, p.area
FROM Plot p
LEFT JOIN LandInspection li ON p.plot_id = li.plot_id
WHERE li.inspection_id IS NULL
ORDER BY p.plot_id;

-- Q6. Number of plots in each Mauza (including Mauzas with zero plots).
SELECT m.mauza_id, m.mauza_name, COUNT(p.plot_id) AS total_plots
FROM Mauza m
LEFT JOIN Plot p ON m.mauza_id = p.mauza_id
GROUP BY m.mauza_id, m.mauza_name
ORDER BY m.mauza_name;

-- Q7. Count mutations assigned to each revenue officer.
SELECT ro.officer_number, ro.officer_type,
       COUNT(mu.mutation_id) AS total_mutations
FROM RevenueOfficer ro
LEFT JOIN Mutation mu ON ro.officer_id = mu.sub_tehsildar_officer_id
GROUP BY ro.officer_id, ro.officer_number, ro.officer_type
HAVING COUNT(mu.mutation_id) >= 0
ORDER BY total_mutations DESC;

-- Q8. Mauzas whose total registered plot area is greater than 100.
SELECT m.mauza_name, SUM(p.area) AS total_area
FROM Mauza m
JOIN Plot p ON m.mauza_id = p.mauza_id
GROUP BY m.mauza_id, m.mauza_name
HAVING SUM(p.area) > 100
ORDER BY total_area DESC;

-- Q9. Persons who own at least one plot (IN subquery).
SELECT person_id, first_name, last_name, cnic
FROM Person
WHERE person_id IN (SELECT person_id FROM OwnershipShare)
ORDER BY person_id;

-- Q10. Plot(s) having the maximum area.
SELECT plot_id, khasra_number, area
FROM Plot
WHERE area = (SELECT MAX(area) FROM Plot);

-- Q11. Owners holding more than 50 percent of a plot (correlated subquery).
SELECT per.person_id, per.first_name, per.last_name,
       p.khasra_number, os.share_percent
FROM OwnershipShare os
JOIN Person per ON per.person_id = os.person_id
JOIN Plot p ON p.plot_id = os.plot_id
WHERE os.share_percent > 50;

-- Q12. Rank plots by area within each Mauza.
SELECT m.mauza_name, p.khasra_number, p.area,
       RANK() OVER (PARTITION BY m.mauza_id ORDER BY p.area DESC) AS area_rank
FROM Plot p
JOIN Mauza m ON m.mauza_id = p.mauza_id
ORDER BY m.mauza_name, area_rank;

-- Q13. Recursive CTE: show a plot and all its descendant subdivisions.
-- Change 1 to a valid parent plot_id if required.
WITH RECURSIVE SubdivisionTree AS (
    SELECT plot_id, khasra_number, parent_plot_id, 1 AS level
    FROM Plot
    WHERE plot_id = 1
    UNION ALL
    SELECT p.plot_id, p.khasra_number, p.parent_plot_id, st.level + 1
    FROM Plot p
    JOIN SubdivisionTree st ON p.parent_plot_id = st.plot_id
)
SELECT * FROM SubdivisionTree ORDER BY level, plot_id;

-- Q14. UNION: list persons and identify which are also revenue officers.
SELECT person_id, first_name, last_name, 'Person' AS record_role
FROM Person
UNION
SELECT p.person_id, p.first_name, p.last_name, 'Revenue Officer' AS record_role
FROM Person p
JOIN RevenueOfficer ro ON ro.person_id = p.person_id
ORDER BY person_id, record_role;

-- Q15. EXCEPT: persons who are not registered as revenue officers.
SELECT person_id, first_name, last_name
FROM Person
EXCEPT
SELECT p.person_id, p.first_name, p.last_name
FROM Person p
JOIN RevenueOfficer ro ON ro.person_id = p.person_id;

-- Q16. Pending mutations and number of days since submission.
SELECT mutation_id, submitted_at,
       CURRENT_DATE - submitted_at::date AS days_pending
FROM Mutation
WHERE mutation_status = 'Pending'
ORDER BY days_pending DESC;

-- Q17. Objections with the related mutation and plot.
SELECT o.objection_id, o.reason, o.objection_status,
       o.filed_at, mu.mutation_id, p.khasra_number
FROM Objection o
JOIN Mutation mu ON mu.mutation_id = o.mutation_id
JOIN Plot p ON p.plot_id = mu.plot_id
ORDER BY o.objection_id;

-- Q18. Total tax collected per district.
SELECT d.district_name, COALESCE(SUM(pay.payment_amount), 0) AS total_collected
FROM District d
JOIN Tehsil t ON t.district_id = d.district_id
JOIN Mauza m ON m.tehsil_id = t.tehsil_id
JOIN Plot pl ON pl.mauza_id = m.mauza_id
JOIN LandTaxAssessment a ON a.plot_id = pl.plot_id
JOIN LandTaxPayment pay ON pay.assessment_id = a.assessment_id
GROUP BY d.district_id, d.district_name
ORDER BY d.district_name;

-- Q19. Revenue officers who verified at least one document.
SELECT DISTINCT ro.officer_id, ro.officer_number, ro.officer_type
FROM RevenueOfficer ro
JOIN DocumentVerification dv ON dv.officer_id = ro.officer_id
ORDER BY ro.officer_id;

-- Q20. Every mutation with its documents and verification status, if available.
SELECT mu.mutation_id, md.document_type, dv.verification_status,
       dv.verified_at
FROM Mutation mu
LEFT JOIN MutationDocument md ON md.mutation_id = mu.mutation_id
LEFT JOIN DocumentVerification dv ON dv.document_id = md.document_id
ORDER BY mu.mutation_id, md.document_id, dv.verification_id
LIMIT 100;
