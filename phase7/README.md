# Phase 7 — Queries, Views and Indexes

## Contents
- `queries.sql`: 20 domain queries with comments describing the question and SQL concept.
- `views.sql`: ownership, pending-workflow, restricted-directory and tax-reporting views.
- `indexes.sql`: two indexes with matching EXPLAIN ANALYZE statements to run before and after.
- `test_cases.md`: test plan.

## Query coverage
- Q1–Q5: multi-table joins, including outer joins.
- Q6–Q8: GROUP BY and HAVING.
- Q9–Q11: subqueries, including a correlated subquery.
- Q12–Q13: window function and CTE.
- Q14–Q15: UNION and EXCEPT.
- Q16–Q20: useful domain workflow and reporting queries.

Run the files after Phase 6. Save actual query outputs and before/after execution plans in an `evidence/` folder. Never invent sample outputs or claim that an index improved performance without measured evidence.

