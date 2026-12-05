-- Deploy schemas/public/domains/origin to pg
-- requires: schemas/public/schema

BEGIN;
-- constructive://app is the Desktop renderer's origin (a privileged standard scheme).
CREATE DOMAIN origin AS text CHECK (value ~ '^(https?://[^/\s]+|constructive://app)$');
COMMENT ON DOMAIN origin IS E'@name constructiveInternalTypeOrigin';
COMMIT;

