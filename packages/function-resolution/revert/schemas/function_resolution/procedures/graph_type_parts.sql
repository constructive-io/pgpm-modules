-- Revert schemas/function_resolution/procedures/graph_type_parts from pg

BEGIN;

DROP FUNCTION function_resolution.graph_type_parts(text);

COMMIT;
