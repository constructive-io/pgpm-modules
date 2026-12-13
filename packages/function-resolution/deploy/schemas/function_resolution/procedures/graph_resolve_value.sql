-- Deploy schemas/function_resolution/procedures/graph_resolve_value to pg
-- requires: schemas/function_resolution/schema
-- requires: errors:schemas/errors/procedures/raise_error
-- requires: schemas/function_resolution/procedures/graph_ref_target
-- requires: schemas/function_resolution/procedures/graph_plain_value

BEGIN;

-- graph_resolve_value: the value a flow-graph prop holds once its reference,
-- if it is one, is followed. Returns {"ready": true, "value": ...}, with no
-- "value" key when the target has none, or {"ready": false} when the target
-- node has not produced its output yet.
--
--   scope    {"path": [...], "values": {"/a/b": {...}, "/a/b.prop": {...}}} —
--            where the graph being evaluated sits, and what the references
--            that leave it resolved to when it started (see graph_scope_values)
--   nodes    {name: {"type", "props"}} for the nodes of that graph
--   outputs  {name: {port: value}} for its nodes that have completed
--
-- A {"literal": <json>} value is that JSON as written: unwrapped once and
-- never followed, so it can hold something shaped like a reference.
--
-- A reference without '.prop' takes the target's "value" output, else its
-- first output; one with '.prop' takes that prop of the target, itself resolved.
-- The "default" of a core:graphInput or core:graphProp is plain data however it
-- is reached: it comes back as stored, a reference inside it never followed.
CREATE FUNCTION function_resolution.graph_resolve_value(
    value jsonb,
    scope jsonb,
    nodes jsonb,
    outputs jsonb,
    chain text[] DEFAULT '{}'
) RETURNS jsonb AS $$
DECLARE
    scope_path text[] := ARRAY(SELECT jsonb_array_elements_text(COALESCE(graph_resolve_value.scope -> 'path', '[]'::jsonb)));
    target jsonb := function_resolution.graph_ref_target(scope_path, graph_resolve_value.value);
    path text[];
    name text;
    prop text;
    key text;
    output jsonb;
BEGIN
    IF target IS NULL THEN
        RETURN jsonb_build_object('ready', true, 'value', function_resolution.graph_plain_value(graph_resolve_value.value));
    END IF;

    path := ARRAY(SELECT jsonb_array_elements_text(target -> 'path'));
    name := path[cardinality(path)];
    prop := target ->> 'prop';
    key := '/' || array_to_string(path, '/') || COALESCE('.' || prop, '');

    IF name IS NOT NULL AND path[1:cardinality(path) - 1] = scope_path AND graph_resolve_value.nodes ? name THEN
        IF prop IS NOT NULL THEN
            IF key = ANY (graph_resolve_value.chain) THEN
                PERFORM errors.raise_error('GRAPH_REF_CYCLE', jsonb_build_object('ref', graph_resolve_value.value ->> 'ref'), 'public');
            END IF;
            SELECT p.value -> 'value' INTO output
            FROM jsonb_array_elements(graph_resolve_value.nodes -> name -> 'props') AS p
            WHERE p.value ->> 'name' = prop
            LIMIT 1;
            IF output IS NULL THEN
                RETURN jsonb_build_object('ready', true);
            END IF;
            IF prop = 'default' AND graph_resolve_value.nodes -> name ->> 'type' IN ('core:graphInput', 'core:graphProp') THEN
                RETURN jsonb_build_object('ready', true, 'value', function_resolution.graph_plain_value(output));
            END IF;
            RETURN function_resolution.graph_resolve_value(output, graph_resolve_value.scope, graph_resolve_value.nodes, graph_resolve_value.outputs, graph_resolve_value.chain || key);
        END IF;
        output := graph_resolve_value.outputs -> name;
        IF output IS NULL OR jsonb_typeof(output) <> 'object' THEN
            RETURN jsonb_build_object('ready', false);
        END IF;
        IF output ? 'value' THEN
            RETURN jsonb_build_object('ready', true, 'value', output -> 'value');
        END IF;
        RETURN jsonb_build_object('ready', true)
            || COALESCE((SELECT jsonb_build_object('value', e.value) FROM jsonb_each(output) AS e LIMIT 1), '{}'::jsonb);
    END IF;

    IF graph_resolve_value.scope -> 'values' ? key THEN
        RETURN graph_resolve_value.scope -> 'values' -> key;
    END IF;

    PERFORM errors.raise_error('GRAPH_REF_NOT_FOUND', jsonb_build_object('ref', graph_resolve_value.value ->> 'ref', 'scope', '/' || array_to_string(scope_path, '/')), 'public');
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
