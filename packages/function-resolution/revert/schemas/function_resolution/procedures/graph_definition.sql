-- Revert schemas/function_resolution/procedures/graph_definition from pg

BEGIN;

DROP FUNCTION function_resolution.graph_definition(jsonb, jsonb, jsonb, text);

COMMIT;
