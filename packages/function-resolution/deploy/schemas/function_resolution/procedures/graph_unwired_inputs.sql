-- Deploy schemas/function_resolution/procedures/graph_unwired_inputs to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_boundary_name
-- requires: schemas/function_resolution/procedures/graph_unwired_input
-- requires: schemas/function_resolution/procedures/graph_resolve_value

BEGIN;

-- graph_unwired_inputs: the inputs a node takes from its own props.
--
-- An input port no edge reaches takes the node's prop of the same name,
-- resolved like any prop, else the default its definition declares; a wire
-- always wins. The ports are the definition's "inputs" and, for a subnet or a
-- stored definition, the ones its core:graphInput nodes declare, and "items"
-- for a core:forEach. A port that
-- takes several wires has no single value and is left alone.
--
-- Returns {"ready": true, "inputs": {port: value}}, or {"ready": false} while
-- a node one of those props refers to is still running.
CREATE FUNCTION function_resolution.graph_unwired_inputs(
    node jsonb,
    definition jsonb,
    edges jsonb,
    scope jsonb,
    nodes jsonb,
    outputs jsonb
) RETURNS jsonb AS $$
DECLARE
    port text;
    stored jsonb;
    resolved jsonb;
    inputs jsonb := '{}'::jsonb;
BEGIN
    FOR port IN
        SELECT i.value ->> 'name'
        FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_unwired_inputs.definition -> 'inputs') = 'array' THEN graph_unwired_inputs.definition -> 'inputs' ELSE '[]'::jsonb END) AS i
        WHERE (i.value ->> 'multi')::boolean IS NOT TRUE
        UNION
        SELECT function_resolution.graph_boundary_name(n.value)
        FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_unwired_inputs.definition -> 'graph' -> 'nodes') = 'array' THEN graph_unwired_inputs.definition -> 'graph' -> 'nodes' ELSE '[]'::jsonb END) AS n
        WHERE n.value ->> 'type' = 'core:graphInput'
        UNION
        SELECT 'items' WHERE graph_unwired_inputs.node ->> 'type' = 'core:forEach'
    LOOP
        CONTINUE WHEN port IS NULL OR EXISTS (
            SELECT 1
            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_unwired_inputs.edges) = 'array' THEN graph_unwired_inputs.edges ELSE '[]'::jsonb END) AS e
            WHERE e.value -> 'dst' ->> 'node' = graph_unwired_inputs.node ->> 'name' AND e.value -> 'dst' ->> 'port' = port
        );
        stored := function_resolution.graph_unwired_input(graph_unwired_inputs.node, port, graph_unwired_inputs.definition -> 'props');
        CONTINUE WHEN stored IS NULL;
        resolved := function_resolution.graph_resolve_value(stored, graph_unwired_inputs.scope, graph_unwired_inputs.nodes, graph_unwired_inputs.outputs);
        IF NOT (resolved -> 'ready')::boolean THEN
            RETURN jsonb_build_object('ready', false);
        END IF;
        IF resolved ? 'value' THEN
            inputs := inputs || jsonb_build_object(port, resolved -> 'value');
        END IF;
    END LOOP;
    RETURN jsonb_build_object('ready', true, 'inputs', inputs);
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
