-- Deploy schemas/function_resolution/procedures/graph_definition to pg

-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_type_parts
-- requires: schemas/function_resolution/procedures/graph_definition_key

BEGIN;

-- graph_definition: the stored definition a flow-graph node is an instance of,
-- out of the definitions a graph carries, or NULL when it carries none for it.
-- A definition is identified by context, category and name. The node's type
-- gives the category and name; the context is the node's own, else the one of
-- the scope it runs in, else the graph's. The node's name plays no part.
CREATE FUNCTION function_resolution.graph_definition(
    definitions jsonb,
    node jsonb,
    scope jsonb,
    context text
) RETURNS jsonb AS $$
    SELECT d.value
    FROM jsonb_array_elements(graph_definition.definitions) AS d
    WHERE function_resolution.graph_definition_key(d.value) =
        COALESCE(graph_definition.node ->> 'context', graph_definition.scope ->> 'context', graph_definition.context)
        || ':' || array_to_string(function_resolution.graph_type_parts(graph_definition.node ->> 'type'), ':')
    LIMIT 1;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_definition(jsonb, jsonb, jsonb, text) TO authenticated;

COMMIT;
