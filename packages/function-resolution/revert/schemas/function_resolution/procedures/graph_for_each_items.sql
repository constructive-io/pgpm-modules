-- Revert schemas/function_resolution/procedures/graph_for_each_items from pg

BEGIN;

DROP FUNCTION function_resolution.graph_for_each_items(jsonb, jsonb, jsonb);

COMMIT;
