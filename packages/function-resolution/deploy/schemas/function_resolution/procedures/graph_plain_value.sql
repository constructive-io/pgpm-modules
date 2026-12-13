-- Deploy schemas/function_resolution/procedures/graph_plain_value to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_plain_value: the value a stored flow-graph prop value stands for.
--
-- A one-key object {"literal": <json>} stands for that JSON as written, so a
-- value shaped like a reference can be stored without being followed. It is
-- unwrapped once: {"literal": {"literal": 1}} stands for {"literal": 1}. Any
-- other value stands for itself.
CREATE FUNCTION function_resolution.graph_plain_value(
    value jsonb
) RETURNS jsonb AS $$
    SELECT CASE
        WHEN jsonb_typeof(graph_plain_value.value) = 'object'
            AND graph_plain_value.value ? 'literal'
            AND (SELECT count(*) FROM jsonb_object_keys(graph_plain_value.value)) = 1
        THEN graph_plain_value.value -> 'literal'
        ELSE graph_plain_value.value
    END;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_plain_value(jsonb) TO authenticated;

COMMIT;
