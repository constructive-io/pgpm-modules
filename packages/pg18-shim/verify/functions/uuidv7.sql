-- Verify pgpm-pg18-shim:functions/uuidv7 on pg

BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;

DO $verify$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
    WHERE n.nspname IN ('pg_catalog', 'public')
      AND p.proname = 'uuidv7'
      AND p.prokind = 'f'
      AND p.pronargs = p.pronargdefaults
      AND p.prorettype = 'pg_catalog.uuid'::pg_catalog.regtype
      AND NOT p.proretset
  ) THEN
    RAISE EXCEPTION 'no zero-argument uuidv7() returning uuid found in pg_catalog or public';
  END IF;
END;
$verify$;

ROLLBACK;
