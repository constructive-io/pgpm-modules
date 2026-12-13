-- Verify schemas/function_resolution/procedures/graph_ref_reads  on pg

BEGIN;

SELECT assert_function('function_resolution.graph_ref_reads(jsonb, text[], text[], jsonb, text[])'::regprocedure);

ROLLBACK;
