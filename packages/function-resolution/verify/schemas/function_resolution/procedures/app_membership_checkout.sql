-- Verify schemas/function_resolution/procedures/app_membership_checkout on pg

BEGIN;

SELECT assert_function('function_resolution.app_membership_checkout()'::regprocedure);

ROLLBACK;
