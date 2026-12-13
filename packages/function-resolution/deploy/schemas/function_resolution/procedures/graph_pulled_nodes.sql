-- Deploy schemas/function_resolution/procedures/graph_pulled_nodes to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_level
-- requires: schemas/function_resolution/procedures/graph_pulled

BEGIN;

-- graph_pulled_nodes: the nodes of a running subnet that run, as an array
-- (function_resolution.graph_pulled). Takes what graph_ref_cycle takes.
--
--   nodes        {name: node} for the nodes of the subnet
--   edges        its edges
--   subnets      {name: {"graph": {"nodes", "edges"}}} for its inline subnets
--   definitions  the definitions it carries
--   scope        where the subnet sits ({"path": [...]})
--   context      its context
CREATE FUNCTION function_resolution.graph_pulled_nodes(
    nodes jsonb,
    edges jsonb,
    subnets jsonb,
    definitions jsonb,
    scope jsonb,
    context text
) RETURNS jsonb AS $$
    SELECT COALESCE(jsonb_agg(graph_pulled_nodes.nodes -> p.name), '[]'::jsonb)
    FROM unnest(function_resolution.graph_pulled(
        function_resolution.graph_level(graph_pulled_nodes.nodes, graph_pulled_nodes.subnets),
        graph_pulled_nodes.edges,
        ARRAY(SELECT jsonb_array_elements_text(COALESCE(graph_pulled_nodes.scope -> 'path', '[]'::jsonb))),
        graph_pulled_nodes.context,
        graph_pulled_nodes.definitions
    )) AS p(name);
$$ LANGUAGE sql STABLE;

COMMIT;
