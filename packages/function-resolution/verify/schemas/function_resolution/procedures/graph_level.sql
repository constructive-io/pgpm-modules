-- Verify schemas/function_resolution/procedures/graph_level  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_level(jsonb, jsonb)'::regprocedure);

ROLLBACK;
