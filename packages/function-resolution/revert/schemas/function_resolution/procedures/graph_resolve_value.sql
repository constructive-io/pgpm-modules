-- Revert schemas/function_resolution/procedures/graph_resolve_value from pg

BEGIN;

DROP FUNCTION function_resolution.graph_resolve_value(jsonb, jsonb, jsonb, jsonb, text[]);

COMMIT;
