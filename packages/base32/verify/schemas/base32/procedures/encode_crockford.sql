-- Verify schemas/base32/procedures/encode_crockford  on pg

BEGIN;

SELECT assert_function('base32.encode_crockford(bytea, boolean)'::regprocedure);

DO $$
BEGIN
  IF base32.encode_crockford(decode('00010203040506070809', 'hex'), true)
      IS DISTINCT FROM '000G-40R4-0M30-E209' THEN
    RAISE EXCEPTION 'Unexpected Crockford Base32 encoding';
  END IF;
END;
$$;

ROLLBACK;
