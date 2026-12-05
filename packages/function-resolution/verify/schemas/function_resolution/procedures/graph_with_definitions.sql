-- Verify schemas/function_resolution/procedures/graph_with_definitions  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_with_definitions(jsonb, jsonb)'::regprocedure);

ROLLBACK;
