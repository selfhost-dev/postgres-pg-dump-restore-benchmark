SELECT format('SELECT %L AS tbl, count(*), max(id) FROM %I;',
  tablename, tablename)
FROM pg_tables WHERE schemaname = 'public'
ORDER BY tablename \gexec

SELECT count(*) AS indexes FROM pg_indexes
WHERE schemaname = 'public';

SELECT count(*) AS foreign_keys FROM pg_constraint
WHERE contype = 'f';

SELECT extname FROM pg_extension ORDER BY extname;
