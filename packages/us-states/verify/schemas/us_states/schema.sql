-- Verify schemas/us_states/schema on pg

BEGIN;

SELECT assert_schema('us_states'::regnamespace);

ROLLBACK;
