-- Revert schemas/function_resolution/procedures/graph_scope_values from pg

BEGIN;

DROP FUNCTION function_resolution.graph_scope_values(jsonb, jsonb, text[], text[], jsonb, jsonb, jsonb, text, jsonb, jsonb);

COMMIT;
