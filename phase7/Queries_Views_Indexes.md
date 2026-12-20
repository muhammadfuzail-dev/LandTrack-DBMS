# LandTrack-DBMS — Phase 7: Queries, Views and Indexes

**Course:** Database Systems  
**Instructor:** Ahmad Hassan  
**Group:** LandTrack Team  
**Members:** Muhammad Fuzail (bcsf25m037), Hayan Ullah (bcsf25m056)  
**University:** PUCIT, University of the Punjab

## 1. Overview
This phase contains 20 SQL queries, three views and two indexes. The queries use the tables and columns defined in the supplied Phase 6 `schema.sql`.

## 2. Query coverage

| Query range | SQL concepts / purpose                                                  |
| ----------- | ----------------------------------------------------------------------- |
| Q1–Q5       | Multi-table JOINs and LEFT JOIN                                         |
| Q6–Q8       | GROUP BY, aggregate functions and HAVING                                |
| Q9–Q11      | IN, scalar and correlated subquery                                      |
| Q12         | Window function using RANK()                                            |
| Q13         | Recursive CTE for plot subdivisions                                     |
| Q14–Q15     | UNION and EXCEPT                                                        |
| Q16–Q20     | Pending mutations, objections, tax collection and document verification |

Full executable statements are in `queries.sql`.

## 3. Views

1. **CurrentOwnership** — displays plot, Mauza, owner and ownership percentage.
2. **PendingMutations** — displays mutations whose status is `Pending`.
3. **PlotTaxSummary** — displays assessed amount, outstanding balance and recorded payments.

Executable definitions are in `views.sql`.

## 4. Indexes

1. **idx_plot_khasra_mauza** — composite index on `Plot(khasra_number, mauza_id)`.
2. **idx_mutation_status** — index on `Mutation(mutation_status)`.

Definitions and EXPLAIN test statements are in `indexes.sql`.

## 5. Execution and evidence
Execute the SQL files against the Phase 6 PostgreSQL database. Add screenshots of actual query execution, view results and EXPLAIN plans in the `evidence/` folder.

**Important:** No query result or EXPLAIN plan is claimed here as measured evidence. Actual output depends on the data loaded and PostgreSQL's query planner. A sequential scan on a small table does not by itself mean an index is invalid.

## 6. Relationship to Phase 6
The SQL in this phase uses the Phase 6 tables, including `District`, `Tehsil`, `Mauza`, `Plot`, `Person`, `OwnershipShare`, `Mutation`, `MutationType`, `RevenueOfficer`, `OfficerAssignment`, `LandInspection`, `Objection`, `DocumentVerification`, `MutationDocument`, `LandTaxAssessment` and `LandTaxPayment`.

## 7. Project scope
LandTrack-DBMS is an academic prototype using synthetic data. It is not an official Punjab government land-record system.
