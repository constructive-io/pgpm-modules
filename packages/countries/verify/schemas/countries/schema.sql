-- Verify schemas/countries/schema on pg

BEGIN;

SELECT assert_schema('countries'::regnamespace);

ROLLBACK;
