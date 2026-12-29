-- Revert schemas/countries/tables/countries/seeds/countries from pg

BEGIN;

DELETE FROM countries.countries;

COMMIT;
