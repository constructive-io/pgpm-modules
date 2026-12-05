-- Verify schemas/function_resolution/procedures/graph_definition  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_definition(jsonb, jsonb, jsonb, text)'::regprocedure);

ROLLBACK;
