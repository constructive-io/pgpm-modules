-- Verify schemas/countries/tables/countries/seeds/countries on pg

BEGIN;

DO $$
BEGIN
  ASSERT (SELECT count(*) FROM countries.countries) = 252,
    'Expected 252 rows in countries.countries';
  ASSERT (SELECT count(*) FROM countries.countries WHERE alpha3 IS NOT NULL) = 250,
    'Expected 250 rows with ISO 3166-1 alpha-3 codes';
  ASSERT (SELECT EXISTS (
    SELECT 1 FROM countries.countries
    WHERE code = 'US' AND alpha3 = 'USA' AND dial_code = '+1'
      AND currency_code = 'USD' AND flag_slug = 'us' AND flag_svg = '3x2/US.svg'
  )), 'Expected US row in countries.countries';
END $$;

ROLLBACK;
