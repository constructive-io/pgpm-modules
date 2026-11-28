-- Verify pgpm-pg18-shim:functions/uuidv7 on pg

BEGIN;
SET LOCAL search_path = pg_catalog, public, pg_temp;

DO $verify$
BEGIN
  IF uuidv7()::text !~ '^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$' THEN
    RAISE EXCEPTION 'uuidv7() did not generate an RFC 9562 UUIDv7';
  END IF;
END;
$verify$;

ROLLBACK;
