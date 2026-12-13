-- Deploy schemas/function_resolution/procedures/graph_read_props to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_boundary_name

BEGIN;

-- graph_read_props: the props of a node that are read.
--
-- The wire into an input wins over the prop of the same name, so that prop is
-- never read and nothing waits on what it refers to, unless the node also
-- takes a prop of that name: a subnet through a core:graphProp, any other
-- node through the props its definition declares (a type with no definition
-- may declare any).
--
--   node        the node, a subnet carrying its own "nodes"
--   wires       the edges of the graph that holds it
--   definition  what the node runs: for a subnet its {"graph": {"nodes"}} when
--               it is not on the node, for any other node its definition, or
--               NULL when it has none
--
-- Returns the node's props that are read, in the order they are stored.
CREATE FUNCTION function_resolution.graph_read_props(
    node jsonb,
    wires jsonb,
    definition jsonb
) RETURNS jsonb AS $$
    SELECT COALESCE(jsonb_agg(p.value ORDER BY p.at), '[]'::jsonb)
    FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_read_props.node -> 'props') = 'array' THEN graph_read_props.node -> 'props' ELSE '[]'::jsonb END) WITH ORDINALITY AS p(value, at)
    WHERE NOT EXISTS (
        SELECT 1
        FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_read_props.wires) = 'array' THEN graph_read_props.wires ELSE '[]'::jsonb END) AS w
        WHERE w.value -> 'dst' ->> 'node' = graph_read_props.node ->> 'name' AND w.value -> 'dst' ->> 'port' = p.value ->> 'name'
    ) OR CASE
        WHEN graph_read_props.node ->> 'type' IN ('core:subnet', 'core:forEach') THEN (
            graph_read_props.node ->> 'type' = 'core:forEach' AND p.value ->> 'name' IN ('seed', 'key', 'bind')
        ) OR EXISTS (
            SELECT 1
            FROM jsonb_array_elements(CASE
                WHEN jsonb_typeof(graph_read_props.definition -> 'graph' -> 'nodes') = 'array' THEN graph_read_props.definition -> 'graph' -> 'nodes'
                WHEN jsonb_typeof(graph_read_props.node -> 'nodes') = 'array' THEN graph_read_props.node -> 'nodes'
                ELSE '[]'::jsonb
            END) AS n
            WHERE n.value ->> 'type' = 'core:graphProp' AND function_resolution.graph_boundary_name(n.value) = p.value ->> 'name'
        )
        ELSE graph_read_props.definition IS NULL OR EXISTS (
            SELECT 1
            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_read_props.definition -> 'props') = 'array' THEN graph_read_props.definition -> 'props' ELSE '[]'::jsonb END) AS d
            WHERE d.value ->> 'name' = p.value ->> 'name'
        )
    END;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_read_props(jsonb, jsonb, jsonb) TO authenticated;

COMMIT;
