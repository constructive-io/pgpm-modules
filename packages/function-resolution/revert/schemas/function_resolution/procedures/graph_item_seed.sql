-- Revert schemas/function_resolution/procedures/graph_item_seed from pg

BEGIN;

DROP FUNCTION function_resolution.graph_item_seed(bigint, integer);

COMMIT;
