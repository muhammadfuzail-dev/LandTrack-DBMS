# LandTrack-DBMS — Phase 7

## Contents
- `Queries_Views_Indexes.md`: written explanation and documentation.
- `queries.sql`: 20 SQL queries for domain reporting and analysis.
- `views.sql`: three reporting views.
- `indexes.sql`: two indexes and their EXPLAIN test queries.
- `evidence/`: place actual screenshots and query-plan evidence here.

## Requirements
PostgreSQL database created using the project's Phase 6 files:
1. `phase6/schema.sql`
2. `phase6/sample_data.sql`

## Execution order
Run the files in this order in pgAdmin Query Tool or psql:
1. `queries.sql`
2. `views.sql`
3. `indexes.sql`

The query file contains SELECT statements. The views and indexes files create database objects.

## Evidence to add
After running the SQL in your own database, add screenshots showing:
- Successful execution of representative JOIN, GROUP BY/HAVING, subquery, window function, recursive CTE and set-operation queries.
- The three created views and sample SELECT results from each view.
- The two indexes and actual `EXPLAIN` output for their test queries.

Do not submit invented or illustrative query results or execution plans. Query results depend on the database contents and PostgreSQL's query planner.

## Important scope note
This is an academic prototype using synthetic data. It is not an official Punjab land-record system.
