-- Verify schemas/function_resolution/procedures/graph_ref_cycle  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_ref_cycle(jsonb, jsonb, jsonb, jsonb, jsonb, text, boolean, boolean)'::regprocedure);

ROLLBACK;
