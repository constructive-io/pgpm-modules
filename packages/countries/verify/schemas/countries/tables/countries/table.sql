-- Verify schemas/countries/tables/countries/table on pg

BEGIN;

SELECT assert_table('countries.countries'::regclass);
SELECT assert_index('countries.countries_dial_code_idx'::regclass, 'countries.countries'::regclass);
SELECT assert_index('countries.countries_currency_code_idx'::regclass, 'countries.countries'::regclass);

ROLLBACK;
