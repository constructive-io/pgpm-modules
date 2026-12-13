-- Revert schemas/function_resolution/procedures/graph_ref_cycle from pg

BEGIN;

DROP FUNCTION function_resolution.graph_ref_cycle(jsonb, jsonb, jsonb, jsonb, jsonb, text, boolean, boolean);

COMMIT;
