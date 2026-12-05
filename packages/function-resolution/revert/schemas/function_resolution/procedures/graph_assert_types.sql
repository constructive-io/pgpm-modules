-- Revert schemas/function_resolution/procedures/graph_assert_types from pg

BEGIN;

DROP FUNCTION function_resolution.graph_assert_types(jsonb);

COMMIT;
