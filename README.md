# LandTrack-DBMS

**Punjab Land Records and Mutation Management System**  
Database Systems Semester Project — simplified 15-table design

## Team
- **Group:** LandTrack Team
- **Muhammad Fuzail** — bcsf25m037
- **Hayan Ullah** — bcsf25m056
- **Repository:** https://github.com/muhammadfuzail-dev/LandTrack-DBMS

> Confirm that both members have GitHub contributor access in the repository settings. The public repository page alone does not prove contributor permissions.

## Project scope
LandTrack is an academic PostgreSQL database prototype for storing administrative locations, plots, people, fractional ownership, mutation applications, supporting documents, objections, tax assessments and payments. It uses fictional sample data and is not an official Punjab government service or a legal record system.

To keep the project understandable and achievable, the database has been reduced from 25 entities to **15 core tables**. The simplified design still demonstrates primary and foreign keys, one-to-many and many-to-many relationships, constraints, joins, subqueries, window functions, views and indexes.

**Application decision:** The simplified plan uses a SQL-script workflow demonstration rather than an AI-built web application. This keeps the focus on Database Systems concepts. Confirm this choice with the instructor if the earlier application-track proposal was already approved.

## Current table list
1. district
2. tehsil
3. mauza
4. land_class
5. person
6. revenue_officer
7. plot
8. ownership_share
9. mutation_type
10. mutation
11. mutation_document
12. mutation_stage
13. objection
14. tax_assessment
15. tax_payment

## Repository structure
- `phase1/` — project proposal
- `phase2/` — SRS-lite
- `phase3/` — entities, attributes, relationships and business rules
- `phase4/` — ERD source and design notes
- `phase5/` — relational mapping and normalization
- `phase6/` — PostgreSQL DDL, sample data and data dictionary
- `phase7/` — queries, views, indexes and test cases
- `phase8/` — advanced-feature implementation checklist
- `phase9/` — application/demo and testing checklist
- `phase10/` — final report, demo and viva checklist
- `docs/` — rubric gap tracker and commit plan

## Setup
1. Create a **new** PostgreSQL database named `landtrack_lite`.
2. Open `phase6/schema.sql` in pgAdmin Query Tool and execute it.
3. Execute `phase6/sample_data.sql`.
4. Execute `phase7/queries.sql`, `phase7/views.sql` and `phase7/indexes.sql`.
5. Follow the test instructions in `phase7/test_cases.md`.

**Important:** `phase6/schema.sql` drops and recreates the 15 tables in the database where it is run. Use a new database named `landtrack_lite`; do not run it on your existing `landtrack` database.

## Project status
This is a simplified working draft, not a claim that every rubric item is already complete. See `docs/RUBRIC_GAP_TRACKER.md` for the remaining evidence and Phase 8–10 work. Do not submit generated sample results, screenshots, query plans or test outcomes as real evidence until you have executed and captured them in PostgreSQL.
