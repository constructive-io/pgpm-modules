-- Revert schemas/function_resolution/procedures/graph_with_definitions from pg

BEGIN;

DROP FUNCTION function_resolution.graph_with_definitions(jsonb, jsonb);

COMMIT;
