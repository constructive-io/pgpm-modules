-- Revert schemas/function_resolution/procedures/graph_for_each_inputs from pg

BEGIN;

DROP FUNCTION function_resolution.graph_for_each_inputs(jsonb);

COMMIT;
