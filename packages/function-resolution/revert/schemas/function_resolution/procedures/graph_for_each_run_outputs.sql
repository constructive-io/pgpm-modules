-- Revert schemas/function_resolution/procedures/graph_for_each_run_outputs from pg

BEGIN;

DROP FUNCTION function_resolution.graph_for_each_run_outputs(jsonb, jsonb);

COMMIT;
