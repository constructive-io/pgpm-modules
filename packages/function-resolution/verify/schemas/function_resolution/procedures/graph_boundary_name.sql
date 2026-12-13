-- Verify schemas/function_resolution/procedures/graph_boundary_name  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_boundary_name(jsonb, text)'::regprocedure);

ROLLBACK;
