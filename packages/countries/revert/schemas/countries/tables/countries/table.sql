-- Revert schemas/countries/tables/countries/table from pg

BEGIN;

DROP INDEX countries.countries_currency_code_idx;
DROP INDEX countries.countries_dial_code_idx;
DROP TABLE countries.countries;

COMMIT;
