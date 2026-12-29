-- Revert schemas/us_states/tables/states/seeds/states from pg

BEGIN;

TRUNCATE us_states.states;

COMMIT;
