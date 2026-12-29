-- Revert schemas/countries/tables/countries/seeds/countries from pg

BEGIN;

TRUNCATE countries.countries CASCADE;

COMMIT;
