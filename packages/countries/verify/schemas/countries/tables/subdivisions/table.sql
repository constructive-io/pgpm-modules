-- Verify schemas/countries/tables/subdivisions/table on pg

BEGIN;

SELECT assert_table('countries.subdivisions'::regclass);
SELECT assert_index('countries.subdivisions_country_code_idx'::regclass, 'countries.subdivisions'::regclass);
SELECT assert_index('countries.subdivisions_name_idx'::regclass, 'countries.subdivisions'::regclass);

ROLLBACK;
