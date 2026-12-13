-- Deploy schemas/function_resolution/procedures/graph_assert_types to pg

-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_assert_types: refuses a flow graph that names a type or a context no
-- definition can have. A node type is always 'category:name', the five
-- structural types included ('core:subnet', 'core:forEach', 'core:graphInput',
-- 'core:graphOutput', 'core:graphProp'), and a context is one word; no part
-- may be empty or contain ':', '/' or whitespace, since '/' separates the
-- names in a node path. Checks every node at every depth, and the graph of every definition.
CREATE FUNCTION function_resolution.graph_assert_types(
    graph jsonb
) RETURNS void AS $$
DECLARE
    item jsonb;
BEGIN
    IF graph_assert_types.graph ? 'context' AND COALESCE(graph_assert_types.graph ->> 'context', '') !~ '^[^:/\s]+$' THEN
        PERFORM errors.raise_error('GRAPH_CONTEXT_INVALID', jsonb_build_object('context', graph_assert_types.graph -> 'context'), 'public');
    END IF;

    FOR item IN SELECT n.value FROM jsonb_array_elements(COALESCE(graph_assert_types.graph -> 'nodes', '[]'::jsonb)) AS n LOOP
        IF COALESCE(item ->> 'type', '') !~ '^[^:/\s]+:[^:/\s]+$' THEN
            PERFORM errors.raise_error('GRAPH_TYPE_INVALID', jsonb_build_object('node', item -> 'name', 'type', item -> 'type'), 'public');
        END IF;
        PERFORM function_resolution.graph_assert_types(item - 'definitions');
    END LOOP;

    FOR item IN SELECT d.value FROM jsonb_array_elements(COALESCE(graph_assert_types.graph -> 'definitions', '[]'::jsonb)) AS d LOOP
        PERFORM function_resolution.graph_assert_types(COALESCE(item -> 'graph', '{}'::jsonb));
    END LOOP;
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its argument. Importing a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_assert_types(jsonb) TO authenticated;

COMMIT;
