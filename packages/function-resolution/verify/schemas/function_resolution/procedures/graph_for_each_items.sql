-- Verify schemas/function_resolution/procedures/graph_for_each_items  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_for_each_items(jsonb,jsonb,jsonb)'::regprocedure);

ROLLBACK;
