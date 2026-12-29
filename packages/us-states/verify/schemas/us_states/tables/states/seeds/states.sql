-- Verify schemas/us_states/tables/states/seeds/states on pg

BEGIN;

DO $$
BEGIN
  ASSERT (SELECT count(*) FROM us_states.states) = 56,
    'Expected 56 rows in us_states.states (50 states + DC + 5 territories)';
  ASSERT (SELECT count(*) FROM us_states.states WHERE is_state) = 50,
    'Expected 50 rows where is_state = true';
  ASSERT (SELECT count(*) FROM us_states.states WHERE is_territory) = 5,
    'Expected 5 rows where is_territory = true';
END $$;

ROLLBACK;
