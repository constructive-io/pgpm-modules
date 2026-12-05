-- Deploy schemas/function_resolution/procedures/graph_resolve_props to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_resolve_value

BEGIN;

-- graph_resolve_props: a node's props ([{name, value}]) with every reference
-- followed. Returns {"ready": true, "props": [...]} — a prop that sets no
-- value, or whose target has none, is left out — or {"ready": false} while a referenced node is still
-- running. See graph_resolve_value for scope, nodes and outputs.
CREATE FUNCTION function_resolution.graph_resolve_props(
    props jsonb,
    scope jsonb,
    nodes jsonb,
    outputs jsonb
) RETURNS jsonb AS $$
DECLARE
    prop jsonb;
    resolved jsonb;
    resolved_props jsonb := '[]'::jsonb;
BEGIN
    IF jsonb_typeof(graph_resolve_props.props) IS DISTINCT FROM 'array' THEN
        RETURN jsonb_build_object('ready', true, 'props', '[]'::jsonb);
    END IF;
    FOR prop IN SELECT p.value FROM jsonb_array_elements(graph_resolve_props.props) AS p WHERE p.value ? 'value' LOOP
        resolved := function_resolution.graph_resolve_value(prop -> 'value', graph_resolve_props.scope, graph_resolve_props.nodes, graph_resolve_props.outputs);
        IF NOT (resolved -> 'ready')::boolean THEN
            RETURN jsonb_build_object('ready', false);
        END IF;
        IF resolved ? 'value' THEN
            resolved_props := resolved_props || jsonb_build_array(prop || jsonb_build_object('value', resolved -> 'value'));
        END IF;
    END LOOP;
    RETURN jsonb_build_object('ready', true, 'props', resolved_props);
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
