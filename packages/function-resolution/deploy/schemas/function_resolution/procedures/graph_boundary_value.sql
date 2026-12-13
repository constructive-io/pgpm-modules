-- Deploy schemas/function_resolution/procedures/graph_boundary_value to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_plain_value
-- requires: schemas/function_resolution/procedures/graph_boundary_name

BEGIN;

-- graph_boundary_value: the value a core:graphInput or core:graphProp node
-- starts with: what the caller passed under the name the node declares, else
-- the node's "default" prop. NULL when there is neither.
CREATE FUNCTION function_resolution.graph_boundary_value(
    node jsonb,
    name text,
    payload jsonb
) RETURNS jsonb AS $$
    SELECT CASE
        WHEN graph_boundary_value.payload ? function_resolution.graph_boundary_name(graph_boundary_value.node, graph_boundary_value.name)
        THEN graph_boundary_value.payload -> function_resolution.graph_boundary_name(graph_boundary_value.node, graph_boundary_value.name)
        ELSE function_resolution.graph_plain_value((
            SELECT p.value -> 'value'
            FROM jsonb_array_elements(graph_boundary_value.node -> 'props') AS p
            WHERE jsonb_typeof(graph_boundary_value.node -> 'props') = 'array' AND p.value ->> 'name' = 'default'
            LIMIT 1
        ))
    END;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_boundary_value(jsonb, text, jsonb) TO authenticated;

COMMIT;
