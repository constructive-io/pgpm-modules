-- Revert schemas/function_resolution/procedures/graph_boundary_name from pg

BEGIN;

DROP FUNCTION function_resolution.graph_boundary_name(jsonb, text);

COMMIT;
