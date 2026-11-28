-- Revert pgpm-pg18-shim:functions/uuidv7 from pg

BEGIN;

DO $revert$
BEGIN
  IF obj_description(to_regprocedure('public.uuidv7()'), 'pg_proc')
     = 'Installed by pgpm-pg18-shim:functions/uuidv7' THEN
    DROP FUNCTION public.uuidv7();
  END IF;
END;
$revert$;

COMMIT;
