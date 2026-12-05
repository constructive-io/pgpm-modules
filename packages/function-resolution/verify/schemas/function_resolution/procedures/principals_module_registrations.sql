-- Verify schemas/function_resolution/procedures/principals_module_registrations  on pg

BEGIN;

SELECT assert_function('function_resolution.principals_module_registrations(uuid)'::regprocedure);

ROLLBACK;
