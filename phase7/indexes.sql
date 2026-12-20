-- Run the EXPLAIN ANALYZE statements marked BEFORE before creating the indexes.
-- Then create the indexes and repeat the same statements marked AFTER.

-- BEFORE index 1:
-- EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM plot WHERE mauza_id = 1 AND khasra_no = 'K-101';
CREATE INDEX IF NOT EXISTS idx_plot_mauza_khasra
ON plot (mauza_id, khasra_no);
-- AFTER index 1:
-- EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM plot WHERE mauza_id = 1 AND khasra_no = 'K-101';

-- BEFORE index 2:
-- EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM mutation WHERE status = 'Pending' ORDER BY application_date;
CREATE INDEX IF NOT EXISTS idx_mutation_status_date
ON mutation (status, application_date);
-- AFTER index 2:
-- EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM mutation WHERE status = 'Pending' ORDER BY application_date;

-- Save actual PostgreSQL plans/screenshots in phase7/evidence/.
-- Small sample tables may still use sequential scans; do not claim improvement
-- unless your own before/after measurements demonstrate it.
