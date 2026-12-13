-- Revert schemas/function_resolution/procedures/graph_unwired_input from pg

BEGIN;

DROP FUNCTION function_resolution.graph_unwired_input(jsonb, text, jsonb);

COMMIT;
