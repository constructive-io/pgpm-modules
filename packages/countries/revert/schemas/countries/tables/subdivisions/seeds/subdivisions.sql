-- Revert schemas/countries/tables/subdivisions/seeds/subdivisions from pg

BEGIN;

TRUNCATE countries.subdivisions;

COMMIT;
