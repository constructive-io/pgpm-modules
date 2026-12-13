-- Verify schemas/function_resolution/procedures/graph_ref_dependencies  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_ref_dependencies(jsonb, text[], jsonb, text, text[], jsonb, jsonb)'::regprocedure);

ROLLBACK;
