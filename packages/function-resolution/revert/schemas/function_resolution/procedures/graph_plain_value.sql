-- Revert schemas/function_resolution/procedures/graph_plain_value from pg

BEGIN;

DROP FUNCTION function_resolution.graph_plain_value(jsonb);

COMMIT;
