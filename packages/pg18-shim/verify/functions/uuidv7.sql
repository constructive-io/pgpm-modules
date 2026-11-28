-- Verify pgpm-pg18-shim:functions/uuidv7 on pg

BEGIN;

DO $verify$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid OPERATOR(pg_catalog.=) p.pronamespace
    WHERE (n.nspname OPERATOR(pg_catalog.=) 'pg_catalog' OR n.nspname OPERATOR(pg_catalog.=) 'public')
      AND p.proname OPERATOR(pg_catalog.=) 'uuidv7'
      AND p.prokind OPERATOR(pg_catalog.=) 'f'
      AND p.pronargs OPERATOR(pg_catalog.=) p.pronargdefaults
      AND p.prorettype OPERATOR(pg_catalog.=) 'pg_catalog.uuid'::pg_catalog.regtype
      AND NOT p.proretset
  ) THEN
    RAISE EXCEPTION 'no zero-argument uuidv7() returning uuid found in pg_catalog or public';
  END IF;
END;
$verify$;

ROLLBACK;
