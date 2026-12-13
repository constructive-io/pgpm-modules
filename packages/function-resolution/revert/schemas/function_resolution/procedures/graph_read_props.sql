-- Revert schemas/function_resolution/procedures/graph_read_props from pg

BEGIN;

DROP FUNCTION function_resolution.graph_read_props(jsonb, jsonb, jsonb);

COMMIT;
