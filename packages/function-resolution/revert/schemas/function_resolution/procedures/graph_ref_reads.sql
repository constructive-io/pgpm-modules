-- Revert schemas/function_resolution/procedures/graph_ref_reads from pg

BEGIN;

DROP FUNCTION function_resolution.graph_ref_reads(jsonb, text[], text[], jsonb, text[]);

COMMIT;
