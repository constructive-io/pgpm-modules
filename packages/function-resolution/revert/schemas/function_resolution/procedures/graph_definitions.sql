-- Revert schemas/function_resolution/procedures/graph_definitions from pg

BEGIN;

DROP FUNCTION function_resolution.graph_definitions(jsonb);

COMMIT;
