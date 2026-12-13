-- Deploy schemas/function_resolution/procedures/graph_for_each_inputs to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_for_each_inputs: the input ports of a core:forEach.
--
--   ports  the ports the core:graphInput nodes of the graph it holds declare:
--          [{"name": text, ...}]
--
-- Returns "items", the list the node runs over, then those ports without
-- "item", "index", "total", "key" and "seed": each run is given those, so they
-- are not ports of the node.
CREATE FUNCTION function_resolution.graph_for_each_inputs(
    ports jsonb
) RETURNS jsonb AS $$
    SELECT jsonb_build_array(jsonb_build_object('name', 'items')) || COALESCE(jsonb_agg(p.value ORDER BY p.at), '[]'::jsonb)
    FROM jsonb_array_elements(graph_for_each_inputs.ports) WITH ORDINALITY AS p(value, at)
    WHERE p.value ->> 'name' NOT IN ('items', 'item', 'index', 'total', 'key', 'seed');
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_for_each_inputs(jsonb) TO authenticated;

COMMIT;
