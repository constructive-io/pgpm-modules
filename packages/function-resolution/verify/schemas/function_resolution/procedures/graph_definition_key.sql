-- Verify schemas/function_resolution/procedures/graph_definition_key  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_definition_key(jsonb)'::regprocedure);

ROLLBACK;
