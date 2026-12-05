-- Verify schemas/function_resolution/procedures/graph_type_parts  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_type_parts(text)'::regprocedure);

ROLLBACK;
