-- Revert schemas/function_resolution/procedures/graph_unwired_inputs from pg

BEGIN;

DROP FUNCTION function_resolution.graph_unwired_inputs(jsonb, jsonb, jsonb, jsonb, jsonb, jsonb);

COMMIT;
