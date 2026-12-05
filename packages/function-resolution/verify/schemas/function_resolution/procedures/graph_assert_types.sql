-- Verify schemas/function_resolution/procedures/graph_assert_types on pg

BEGIN;

SELECT assert_function('function_resolution.graph_assert_types(jsonb)'::regprocedure);

ROLLBACK;
