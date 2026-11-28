\echo Use "CREATE EXTENSION pgpm-pg18-shim" to load this file. \quit
SET LOCAL search_path TO pg_catalog, pg_temp;

DO $EOFCODE$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid = p.pronamespace
    WHERE n.nspname IN ('pg_catalog', 'public')
      AND p.proname = 'uuidv7'
      AND p.prokind = 'f'
      AND p.pronargs = p.pronargdefaults
  ) THEN
    RETURN;
  END IF;

  CREATE FUNCTION public.uuidv7()
  RETURNS uuid
  LANGUAGE sql VOLATILE PARALLEL SAFE
  SET search_path = pg_catalog, pg_temp
  AS $uuid$
    SELECT (pg_catalog.substr(ms, 1, 8) || '-' || pg_catalog.substr(ms, 9) || '-7' || pg_catalog.substr(random_uuid, 16))::uuid
    FROM (
      SELECT pg_catalog.lpad(pg_catalog.to_hex(pg_catalog.floor(extract(epoch FROM pg_catalog.clock_timestamp()) * 1000)::bigint), 12, '0') AS ms,
             pg_catalog.gen_random_uuid()::text AS random_uuid
    ) AS parts;
  $uuid$;

  COMMENT ON FUNCTION public.uuidv7() IS 'Installed by pgpm-pg18-shim:functions/uuidv7';
  GRANT EXECUTE ON FUNCTION public.uuidv7() TO PUBLIC;
END;
$EOFCODE$;