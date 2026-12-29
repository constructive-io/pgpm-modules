-- Revert schemas/us_states/schema from pg

BEGIN;

DROP SCHEMA us_states;

COMMIT;
