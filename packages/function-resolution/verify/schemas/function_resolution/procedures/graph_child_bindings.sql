-- Verify schemas/function_resolution/procedures/graph_child_bindings  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_child_bindings(jsonb, jsonb, jsonb, jsonb, jsonb, text, jsonb, jsonb)'::regprocedure);

ROLLBACK;
