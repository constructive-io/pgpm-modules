\echo Use "CREATE EXTENSION pgpm-pg18-shim" to load this file. \quit
DO $EOFCODE$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_catalog.pg_proc AS p
    JOIN pg_catalog.pg_namespace AS n ON n.oid OPERATOR(pg_catalog.=) p.pronamespace
    WHERE (n.nspname OPERATOR(pg_catalog.=) 'pg_catalog' OR n.nspname OPERATOR(pg_catalog.=) 'public')
      AND p.proname OPERATOR(pg_catalog.=) 'uuidv7'
      AND p.prokind OPERATOR(pg_catalog.=) 'f'
      AND p.pronargs OPERATOR(pg_catalog.=) p.pronargdefaults
  ) THEN
    RETURN;
  END IF;

  CREATE FUNCTION public.uuidv7()
  RETURNS pg_catalog.uuid
  LANGUAGE sql VOLATILE PARALLEL SAFE
  AS $uuid$
    SELECT pg_catalog.concat(
      pg_catalog.substr(ms, 1, 8), '-', pg_catalog.substr(ms, 9), '-7', pg_catalog.substr(random_uuid, 16)
    )::pg_catalog.uuid
    FROM (
      SELECT pg_catalog.lpad(pg_catalog.to_hex(pg_catalog.floor(
               extract(epoch FROM pg_catalog.clock_timestamp()) OPERATOR(pg_catalog.*) 1000
             )::pg_catalog.int8), 12, '0') AS ms,
             pg_catalog.gen_random_uuid()::pg_catalog.text AS random_uuid
    ) AS parts;
  $uuid$;

  COMMENT ON FUNCTION public.uuidv7() IS 'Installed by pgpm-pg18-shim:functions/uuidv7';
  GRANT EXECUTE ON FUNCTION public.uuidv7() TO PUBLIC;
END;
$EOFCODE$;