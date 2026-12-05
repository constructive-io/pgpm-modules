-- Revert schemas/function_resolution/procedures/app_membership_checkout from pg

BEGIN;

DROP FUNCTION function_resolution.app_membership_checkout();

COMMIT;
