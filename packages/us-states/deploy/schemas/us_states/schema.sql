-- Deploy schemas/us_states/schema to pg

-- requires: pgpm-verify:procedures/assert_schema

BEGIN;

CREATE SCHEMA us_states;

COMMIT;
