-- Revert schemas/function_resolution/procedures/graph_ref_target from pg

BEGIN;

DROP FUNCTION function_resolution.graph_ref_target(text[], jsonb, boolean);

COMMIT;
