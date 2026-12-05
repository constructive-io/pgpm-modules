-- Revert schemas/function_resolution/procedures/principals_module_registrations from pg

BEGIN;

DROP FUNCTION function_resolution.principals_module_registrations(uuid);

COMMIT;
