-- Revert schemas/function_resolution/procedures/graph_ref_dependencies from pg

BEGIN;

DROP FUNCTION function_resolution.graph_ref_dependencies(jsonb, text[], jsonb, text, text[], jsonb, jsonb);

COMMIT;
