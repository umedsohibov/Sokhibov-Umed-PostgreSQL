SELECT * FROM daily_top;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM daily_top;
CREATE INDEX shipped_idx ON orders(shipped_on) INCLUDE (id) WHERE shipped_on IS NOT NULL;
SELECT * FROM daily_top;
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM daily_top;
