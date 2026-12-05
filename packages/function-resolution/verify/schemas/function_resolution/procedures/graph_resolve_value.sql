-- Verify schemas/function_resolution/procedures/graph_resolve_value  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_resolve_value(jsonb, jsonb, jsonb, jsonb, text[])'::regprocedure);

ROLLBACK;
