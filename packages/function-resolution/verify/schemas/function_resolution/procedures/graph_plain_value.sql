-- Verify schemas/function_resolution/procedures/graph_plain_value  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_plain_value(jsonb)'::regprocedure);

ROLLBACK;
