-- Revert schemas/countries/tables/subdivisions/table from pg

BEGIN;

DROP INDEX countries.subdivisions_name_idx;
DROP INDEX countries.subdivisions_country_code_idx;
DROP TABLE countries.subdivisions;

COMMIT;
