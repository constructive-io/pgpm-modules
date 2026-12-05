-- Verify schemas/function_resolution/procedures/graph_definitions  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_definitions(jsonb)'::regprocedure);

ROLLBACK;
