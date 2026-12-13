-- Verify schemas/function_resolution/procedures/graph_unwired_input  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_unwired_input(jsonb, text, jsonb)'::regprocedure);

ROLLBACK;
