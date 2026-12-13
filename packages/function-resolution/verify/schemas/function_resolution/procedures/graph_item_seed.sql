-- Verify schemas/function_resolution/procedures/graph_item_seed  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_item_seed(bigint,integer)'::regprocedure);

ROLLBACK;
