-- Revert schemas/function_resolution/procedures/graph_pulled_nodes from pg

BEGIN;

DROP FUNCTION function_resolution.graph_pulled_nodes(jsonb, jsonb, jsonb, jsonb, jsonb, text);

COMMIT;
