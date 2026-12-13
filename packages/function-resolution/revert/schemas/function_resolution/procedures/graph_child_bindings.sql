-- Revert schemas/function_resolution/procedures/graph_child_bindings from pg

BEGIN;

DROP FUNCTION function_resolution.graph_child_bindings(jsonb, jsonb, jsonb, jsonb, jsonb, text, jsonb, jsonb);

COMMIT;
