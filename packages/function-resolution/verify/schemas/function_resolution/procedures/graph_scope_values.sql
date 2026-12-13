-- Verify schemas/function_resolution/procedures/graph_scope_values  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_scope_values(jsonb, jsonb, text[], text[], jsonb, jsonb, jsonb, text, jsonb, jsonb)'::regprocedure);

ROLLBACK;
