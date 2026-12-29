-- Revert schemas/us_states/tables/states/table from pg

BEGIN;

DROP INDEX us_states.states_region_idx;
DROP TABLE us_states.states;

COMMIT;
