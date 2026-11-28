\echo Use "CREATE EXTENSION pgpm-pg18-shim" to load this file. \quit
DO $EOFCODE$
BEGIN
  IF to_regprocedure('pg_catalog.uuidv7(interval)') IS NOT NULL
     OR to_regprocedure('pg_catalog.uuidv7()') IS NOT NULL
     OR to_regprocedure('public.uuidv7()') IS NOT NULL THEN
    RETURN;
  END IF;

  CREATE FUNCTION public.uuidv7()
  RETURNS uuid
  LANGUAGE sql VOLATILE PARALLEL SAFE
  SET search_path = pg_catalog, pg_temp
  AS $uuid$
    SELECT (substr(ms, 1, 8) || '-' || substr(ms, 9) || '-7' || substr(random_uuid, 16))::uuid
    FROM (
      SELECT lpad(to_hex(floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint), 12, '0') AS ms,
             gen_random_uuid()::text AS random_uuid
    ) AS parts;
  $uuid$;

  COMMENT ON FUNCTION public.uuidv7() IS 'Installed by pgpm-pg18-shim:functions/uuidv7';
  GRANT EXECUTE ON FUNCTION public.uuidv7() TO PUBLIC;
END;
$EOFCODE$;