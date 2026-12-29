-- Verify schemas/us_states/tables/states/table on pg

BEGIN;

SELECT assert_table('us_states.states'::regclass);
SELECT assert_index('us_states.states_region_idx'::regclass, 'us_states.states'::regclass);

ROLLBACK;
