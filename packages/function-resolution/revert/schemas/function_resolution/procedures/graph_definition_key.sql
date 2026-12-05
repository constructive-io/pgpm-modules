-- Revert schemas/function_resolution/procedures/graph_definition_key from pg

BEGIN;

DROP FUNCTION function_resolution.graph_definition_key(jsonb);

COMMIT;
