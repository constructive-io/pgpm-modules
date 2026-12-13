-- Verify schemas/function_resolution/procedures/graph_pulled  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_pulled(jsonb, jsonb, text[], text, jsonb)'::regprocedure);

ROLLBACK;
