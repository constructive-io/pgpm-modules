-- Verify schemas/function_resolution/procedures/graph_pulled_nodes  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_pulled_nodes(jsonb, jsonb, jsonb, jsonb, jsonb, text)'::regprocedure);

ROLLBACK;
