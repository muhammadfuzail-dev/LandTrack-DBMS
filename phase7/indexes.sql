-- LandTrack-DBMS | Phase 7 | Two Indexes
-- Run after Phase 6 schema.sql and sample_data.sql.

-- Index 1: supports searches by Khasra number within a Mauza.
CREATE INDEX IF NOT EXISTS idx_plot_khasra_mauza
ON Plot (khasra_number, mauza_id);

-- Test query for Index 1:
EXPLAIN
SELECT *
FROM Plot
WHERE khasra_number = 'K-00045' AND mauza_id = 1;

-- Index 2: supports filtering mutations by their workflow status.
CREATE INDEX IF NOT EXISTS idx_mutation_status
ON Mutation (mutation_status);

-- Test query for Index 2:
EXPLAIN
SELECT *
FROM Mutation
WHERE mutation_status = 'Pending';

-- Note:
-- Save actual EXPLAIN output from your own PostgreSQL database.
-- PostgreSQL may choose a sequential scan for small tables; this is not necessarily an error.
