-- Verify schemas/function_resolution/procedures/graph_unwired_inputs  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_unwired_inputs(jsonb, jsonb, jsonb, jsonb, jsonb, jsonb)'::regprocedure);

ROLLBACK;
