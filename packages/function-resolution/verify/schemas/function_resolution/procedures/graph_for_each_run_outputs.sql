-- Verify schemas/function_resolution/procedures/graph_for_each_run_outputs  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_for_each_run_outputs(jsonb, jsonb)'::regprocedure);

ROLLBACK;
