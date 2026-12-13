-- Revert schemas/function_resolution/procedures/graph_level from pg

BEGIN;

DROP FUNCTION function_resolution.graph_level(jsonb, jsonb);

COMMIT;
