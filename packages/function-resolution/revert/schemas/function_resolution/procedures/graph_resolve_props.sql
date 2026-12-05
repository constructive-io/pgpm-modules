-- Revert schemas/function_resolution/procedures/graph_resolve_props from pg

BEGIN;

DROP FUNCTION function_resolution.graph_resolve_props(jsonb, jsonb, jsonb, jsonb);

COMMIT;
