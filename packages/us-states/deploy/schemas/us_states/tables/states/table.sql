-- Deploy schemas/us_states/tables/states/table to pg

-- requires: schemas/us_states/schema
-- requires: pgpm-verify:procedures/assert_table
-- requires: pgpm-verify:procedures/assert_index

BEGIN;

CREATE TABLE us_states.states (
  code char(2) PRIMARY KEY,
  name text NOT NULL UNIQUE,
  capital text NOT NULL,
  region text NOT NULL,
  fips char(2) NOT NULL UNIQUE,
  iso_code text NOT NULL UNIQUE,
  is_state boolean NOT NULL DEFAULT true,
  is_territory boolean NOT NULL DEFAULT false,
  admitted_on date
);

CREATE INDEX states_region_idx ON us_states.states (region);

COMMIT;
