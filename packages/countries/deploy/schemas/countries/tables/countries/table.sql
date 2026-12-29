-- Deploy schemas/countries/tables/countries/table to pg

-- requires: schemas/countries/schema
-- requires: pgpm-verify:procedures/assert_table
-- requires: pgpm-verify:procedures/assert_index

BEGIN;

CREATE TABLE countries.countries (
  code char(2) PRIMARY KEY,
  alpha3 char(3) UNIQUE,
  name text NOT NULL UNIQUE,
  dial_code text,
  currency_code char(3),
  flag_slug text NOT NULL UNIQUE,
  flag_svg text NOT NULL UNIQUE,
  subdivision_label text
);

CREATE INDEX countries_dial_code_idx ON countries.countries (dial_code);
CREATE INDEX countries_currency_code_idx ON countries.countries (currency_code);

COMMIT;
