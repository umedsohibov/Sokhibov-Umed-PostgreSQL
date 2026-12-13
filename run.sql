\set ON_ERROR_STOP on
BEGIN;
SHOW server_version;
\ir sql/01_schema.sql
\ir sql/02_data.sql
\ir sql/03_cte.sql
\ir sql/04_join.sql
\ir sql/05_window.sql
\ir sql/06_plan.sql
\ir sql/07_star.sql
\ir sql/08_test.sql
ROLLBACK;
