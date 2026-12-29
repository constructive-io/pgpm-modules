-- Deploy schemas/countries/schema to pg

-- requires: pgpm-verify:procedures/assert_schema

BEGIN;

CREATE SCHEMA countries;

COMMIT;
