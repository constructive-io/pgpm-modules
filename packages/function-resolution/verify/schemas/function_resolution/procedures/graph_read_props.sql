-- Verify schemas/function_resolution/procedures/graph_read_props  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_read_props(jsonb, jsonb, jsonb)'::regprocedure);

ROLLBACK;
