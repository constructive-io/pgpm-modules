-- Verify schemas/countries/tables/subdivisions/seeds/subdivisions on pg

BEGIN;

DO $$
BEGIN
  ASSERT (SELECT count(*) FROM countries.subdivisions) = 329,
    'Expected 329 rows in countries.subdivisions';
  ASSERT (SELECT count(DISTINCT country_code) FROM countries.subdivisions) = 14,
    'Expected 14 distinct countries with subdivisions';
  ASSERT (SELECT count(*) FROM countries.subdivisions WHERE country_code = 'US') = 56,
    'Expected 56 US subdivisions';
END $$;

ROLLBACK;
