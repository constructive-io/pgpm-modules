-- Deploy schemas/function_resolution/procedures/graph_level to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_level: the nodes of one graph as an array, each carrying its name and,
-- for an inline subnet or forEach, the "nodes" and "edges" of the graph it
-- holds.
--
--   nodes    {name: node} for the nodes of the graph
--   subnets  {name: {"graph": {"nodes", "edges"}}} for its inline subnets
CREATE FUNCTION function_resolution.graph_level(
    nodes jsonb,
    subnets jsonb
) RETURNS jsonb AS $$
    SELECT COALESCE(jsonb_agg(
        n.value || jsonb_build_object('name', n.key) || CASE
            WHEN n.value ->> 'type' IN ('core:subnet', 'core:forEach') AND jsonb_typeof(graph_level.subnets -> n.key -> 'graph') = 'object'
            THEN jsonb_build_object(
                'nodes', COALESCE(graph_level.subnets -> n.key -> 'graph' -> 'nodes', '[]'::jsonb),
                'edges', COALESCE(graph_level.subnets -> n.key -> 'graph' -> 'edges', '[]'::jsonb)
            )
            ELSE '{}'::jsonb
        END
    ), '[]'::jsonb)
    FROM jsonb_each(CASE WHEN jsonb_typeof(graph_level.nodes) = 'object' THEN graph_level.nodes ELSE '{}'::jsonb END) AS n;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_level(jsonb, jsonb) TO authenticated;

COMMIT;
