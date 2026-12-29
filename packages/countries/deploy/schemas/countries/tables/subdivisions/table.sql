-- Deploy schemas/countries/tables/subdivisions/table to pg

-- requires: schemas/countries/tables/countries/table
-- requires: pgpm-verify:procedures/assert_table
-- requires: pgpm-verify:procedures/assert_index

BEGIN;

CREATE TABLE countries.subdivisions (
  country_code char(2) NOT NULL REFERENCES countries.countries (code) ON DELETE CASCADE,
  code text NOT NULL,
  iso_code text NOT NULL UNIQUE,
  name text NOT NULL,
  PRIMARY KEY (country_code, code)
);

CREATE INDEX subdivisions_country_code_idx ON countries.subdivisions (country_code);
CREATE INDEX subdivisions_name_idx ON countries.subdivisions (name);

COMMIT;
