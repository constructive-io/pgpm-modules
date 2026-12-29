-- Revert schemas/countries/schema from pg

BEGIN;

DROP SCHEMA countries;

COMMIT;
