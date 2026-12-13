-- Deploy schemas/function_resolution/procedures/graph_for_each_outputs to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_for_each_outputs: what a core:forEach gives once every item has run.
--
--   runs  what each run gave, by the position of its item:
--         {"0": {port: value}, "1": {...}}
--
-- Returns {port: [value, ...]}: on every output port the list of what the runs
-- gave there, one entry per item in the order of the items. A run that gave no
-- value on a port keeps its place with a null.
CREATE FUNCTION function_resolution.graph_for_each_outputs(
    runs jsonb
) RETURNS jsonb AS $$
    SELECT COALESCE(jsonb_object_agg(port.name, (
        SELECT jsonb_agg(COALESCE(run.value -> port.name, 'null'::jsonb) ORDER BY run.key::integer)
        FROM jsonb_each(graph_for_each_outputs.runs) AS run
    )), '{}'::jsonb)
    FROM (
        SELECT DISTINCT k.name
        FROM jsonb_each(graph_for_each_outputs.runs) AS run, jsonb_object_keys(run.value) AS k(name)
        WHERE jsonb_typeof(run.value) = 'object'
    ) AS port;
$$ LANGUAGE sql IMMUTABLE;


COMMIT;
