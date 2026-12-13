-- Deploy schemas/function_resolution/procedures/graph_unwired_input to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_plain_value

BEGIN;

-- graph_unwired_input: the stored value an input port takes when no edge
-- reaches it: the node's prop of the same name, else the default the node's
-- definition declares for a prop of that name. NULL when there is neither, so
-- the port is still missing. A default is plain JSON and comes back wrapped
-- as {"literal": ...}, so it is never followed as a reference.
CREATE FUNCTION function_resolution.graph_unwired_input(
    node jsonb,
    port text,
    props jsonb
) RETURNS jsonb AS $$
DECLARE
    stored jsonb;
    fallback jsonb;
BEGIN
    IF jsonb_typeof(graph_unwired_input.node -> 'props') = 'array' THEN
        SELECT p.value -> 'value' INTO stored
        FROM jsonb_array_elements(graph_unwired_input.node -> 'props') AS p
        WHERE p.value ->> 'name' = graph_unwired_input.port
        LIMIT 1;
    END IF;
    IF jsonb_typeof(function_resolution.graph_plain_value(stored)) <> 'null' THEN
        RETURN stored;
    END IF;
    IF jsonb_typeof(graph_unwired_input.props) = 'array' THEN
        SELECT d.value -> 'default' INTO fallback
        FROM jsonb_array_elements(graph_unwired_input.props) AS d
        WHERE d.value ->> 'name' = graph_unwired_input.port
        LIMIT 1;
    END IF;
    IF jsonb_typeof(fallback) <> 'null' THEN
        RETURN jsonb_build_object('literal', fallback);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_unwired_input(jsonb, text, jsonb) TO authenticated;

COMMIT;
