-- Verify schemas/function_resolution/procedures/graph_resolve_props  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_resolve_props(jsonb, jsonb, jsonb, jsonb)'::regprocedure);

ROLLBACK;
