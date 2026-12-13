-- Deploy schemas/function_resolution/procedures/graph_child_bindings to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_resolve_props
-- requires: schemas/function_resolution/procedures/graph_scope_values
-- requires: schemas/function_resolution/procedures/graph_type_parts

BEGIN;

-- graph_child_bindings: what a node that runs as its own execution — an inline
-- subnet or an instance of a stored definition — starts with.
--
-- wires are the edges of the graph that holds the node.
-- function_resolution.graph_read_props is created after this function and
-- looked up when it is called.
--
-- Returns {"ready": true, "props": {name: value}, "scope": {...}}, or
-- {"ready": false} while a referenced node is still running.
--
--   props  the promoted parameters: the values set on the node that are read,
--          references followed; a stored definition adds its declared defaults
--   scope  a subnet stays inside the graph that holds it, so it gets its path
--          and the values of the references that leave it; a stored definition
--          is a graph of its own and starts at the root. Either way the scope
--          names the context its nodes' types are looked up in, when that is
--          not the graph's own
CREATE FUNCTION function_resolution.graph_child_bindings(
    node jsonb,
    definition jsonb,
    scope jsonb,
    nodes jsonb,
    outputs jsonb,
    context text,
    definitions jsonb,
    wires jsonb
) RETURNS jsonb AS $$
DECLARE
    is_subnet boolean := function_resolution.graph_type_parts(graph_child_bindings.node ->> 'type') IN (ARRAY['core', 'subnet'], ARRAY['core', 'forEach']);
    set_props jsonb := function_resolution.graph_read_props(graph_child_bindings.node, graph_child_bindings.wires, graph_child_bindings.definition);
    resolved jsonb;
    props jsonb;
    path text[];
BEGIN
    resolved := function_resolution.graph_resolve_props(set_props, graph_child_bindings.scope, graph_child_bindings.nodes, graph_child_bindings.outputs);
    IF NOT (resolved -> 'ready')::boolean THEN
        RETURN resolved;
    END IF;
    SELECT COALESCE(jsonb_object_agg(p.value ->> 'name', p.value -> 'value'), '{}'::jsonb) INTO props
    FROM jsonb_array_elements(resolved -> 'props') AS p;

    IF NOT is_subnet THEN
        RETURN jsonb_build_object(
            'ready', true,
            'props', COALESCE((
                SELECT jsonb_object_agg(d.value ->> 'name', d.value -> 'default')
                FROM jsonb_array_elements(graph_child_bindings.definition -> 'props') AS d
                WHERE jsonb_typeof(graph_child_bindings.definition -> 'props') = 'array' AND d.value ? 'default'
            ), '{}'::jsonb) || props,
            'scope', jsonb_build_object('context', COALESCE(graph_child_bindings.definition -> 'graph' -> 'context', graph_child_bindings.definition -> 'context'))
        );
    END IF;

    path := ARRAY(SELECT jsonb_array_elements_text(COALESCE(graph_child_bindings.scope -> 'path', '[]'::jsonb))) || (graph_child_bindings.node ->> 'name');
    resolved := function_resolution.graph_scope_values(
        graph_child_bindings.definition -> 'graph' -> 'nodes', graph_child_bindings.definition -> 'graph' -> 'edges', path, path,
        graph_child_bindings.scope, graph_child_bindings.nodes, graph_child_bindings.outputs,
        COALESCE(NULLIF(graph_child_bindings.node ->> 'context', ''), graph_child_bindings.context), graph_child_bindings.definitions,
        graph_child_bindings.definition -> 'graph' -> 'nodes'
    );
    IF NOT (resolved -> 'ready')::boolean THEN
        RETURN resolved;
    END IF;
    RETURN jsonb_build_object('ready', true, 'props', props, 'scope', jsonb_build_object(
        'path', to_jsonb(path),
        'values', resolved -> 'values',
        'context', COALESCE(graph_child_bindings.node ->> 'context', graph_child_bindings.scope ->> 'context')
    ));
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
