-- Deploy schemas/function_resolution/procedures/graph_for_each_run_outputs to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_boundary_name

BEGIN;

-- graph_for_each_run_outputs: what one run of a core:forEach leaves when it
-- has come to rest.
--
--   nodes    the nodes of the graph the run ran
--   outputs  the output ports the run set: {"<port>": <value>}, or NULL
--
-- Returns every port a core:graphOutput node of the graph declares, null where
-- the run left it unset (a branch it did not take), so the item still has its
-- place in every output list.
CREATE FUNCTION function_resolution.graph_for_each_run_outputs(
    nodes jsonb,
    outputs jsonb
) RETURNS jsonb AS $$
    SELECT COALESCE(jsonb_object_agg(COALESCE(function_resolution.graph_boundary_name(n.value), n.value ->> 'name'), NULL::jsonb), '{}'::jsonb)
        || COALESCE(graph_for_each_run_outputs.outputs, '{}'::jsonb)
    FROM jsonb_array_elements(graph_for_each_run_outputs.nodes) AS n
    WHERE n.value ->> 'type' = 'core:graphOutput';
$$ LANGUAGE sql IMMUTABLE;


COMMIT;
