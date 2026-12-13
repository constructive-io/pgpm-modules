-- Revert schemas/function_resolution/procedures/graph_pulled from pg

BEGIN;

DROP FUNCTION function_resolution.graph_pulled(jsonb, jsonb, text[], text, jsonb);

COMMIT;
