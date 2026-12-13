-- Verify schemas/function_resolution/procedures/graph_boundary_value  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_boundary_value(jsonb, text, jsonb)'::regprocedure);

ROLLBACK;
