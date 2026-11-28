-- Revert pgpm-pg18-shim:functions/uuidv7 from pg

BEGIN;
SET LOCAL search_path = pg_catalog, pg_temp;

DO $revert$
BEGIN
  IF pg_catalog.obj_description(pg_catalog.to_regprocedure('public.uuidv7()'), 'pg_proc')
     = 'Installed by pgpm-pg18-shim:functions/uuidv7' THEN
    DROP FUNCTION public.uuidv7();
  END IF;
END;
$revert$;

COMMIT;
