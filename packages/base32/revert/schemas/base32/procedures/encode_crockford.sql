-- Revert schemas/base32/procedures/encode_crockford from pg

BEGIN;

DROP FUNCTION base32.encode_crockford(bytea, boolean);

COMMIT;
