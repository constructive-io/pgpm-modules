-- Revert schemas/function_resolution/procedures/graph_boundary_value from pg

BEGIN;

DROP FUNCTION function_resolution.graph_boundary_value(jsonb, text, jsonb);

COMMIT;
