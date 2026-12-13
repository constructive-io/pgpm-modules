-- Verify schemas/function_resolution/procedures/graph_ref_target  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_ref_target(text[], jsonb, boolean)'::regprocedure);

ROLLBACK;
