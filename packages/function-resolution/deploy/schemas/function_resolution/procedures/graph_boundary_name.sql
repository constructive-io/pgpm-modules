-- Deploy schemas/function_resolution/procedures/graph_boundary_name to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_boundary_name: the port or prop a boundary node declares.
--
-- A core:graphInput or core:graphOutput declares the port named by its
-- "portName" prop, a core:graphProp the prop named by its "propName" prop,
-- when that is a non-empty string; otherwise the node's own name. `name` is
-- the node's name when the node is stored without one.
CREATE FUNCTION function_resolution.graph_boundary_name(
    node jsonb,
    name text DEFAULT NULL
) RETURNS text AS $$
    SELECT COALESCE(
        (
            SELECT NULLIF(p.value ->> 'value', '')
            FROM jsonb_array_elements(graph_boundary_name.node -> 'props') AS p
            WHERE jsonb_typeof(graph_boundary_name.node -> 'props') = 'array'
                AND p.value ->> 'name' = CASE WHEN graph_boundary_name.node ->> 'type' = 'core:graphProp' THEN 'propName' ELSE 'portName' END
                AND jsonb_typeof(p.value -> 'value') = 'string'
            LIMIT 1
        ),
        graph_boundary_name.name,
        graph_boundary_name.node ->> 'name'
    );
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_boundary_name(jsonb, text) TO authenticated;

COMMIT;
