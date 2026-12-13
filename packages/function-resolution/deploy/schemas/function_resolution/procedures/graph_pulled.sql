-- Deploy schemas/function_resolution/procedures/graph_pulled to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_ref_dependencies

BEGIN;

-- graph_pulled: the names of the nodes of a subnet that run.
--
-- Inside a subnet only the nodes one of its outputs reads run: every
-- core:graphOutput, the nodes wired into a node that runs, and the nodes a
-- node that runs refers to. A node nothing reads is dead: it is never
-- queued, and what it refers to is never waited on.
--
--   nodes        the nodes of the subnet, a subnet among them carrying its own
--                "nodes" and "edges"
--   edges        its edges
--   path         where those nodes live
--   context      the context of the subnet
--   definitions  the definitions the graph carries
CREATE FUNCTION function_resolution.graph_pulled(
    nodes jsonb,
    edges jsonb,
    path text[],
    context text,
    definitions jsonb
) RETURNS text[] AS $$
DECLARE
    level jsonb := CASE WHEN jsonb_typeof(graph_pulled.nodes) = 'array' THEN graph_pulled.nodes ELSE '[]'::jsonb END;
    pulled text[] := '{}';
    reached text[];
    upstream text[];
    node jsonb;
    reads jsonb;
BEGIN
    reached := ARRAY(SELECT n.value ->> 'name' FROM jsonb_array_elements(level) AS n WHERE n.value ->> 'type' = 'core:graphOutput');
    WHILE cardinality(reached) > 0 LOOP
        pulled := pulled || reached;
        upstream := ARRAY(
            SELECT e.value -> 'src' ->> 'node'
            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph_pulled.edges) = 'array' THEN graph_pulled.edges ELSE '[]'::jsonb END) AS e
            WHERE e.value -> 'dst' ->> 'node' = ANY (reached)
        );
        FOR node IN SELECT n.value FROM jsonb_array_elements(level) AS n WHERE n.value ->> 'name' = ANY (reached) LOOP
            reads := function_resolution.graph_ref_dependencies(node, graph_pulled.path, graph_pulled.edges, graph_pulled.context, graph_pulled.path, level, graph_pulled.definitions);
            upstream := upstream || ARRAY(SELECT jsonb_array_elements_text(COALESCE(reads -> 'nodes', '[]'::jsonb)));
        END LOOP;
        reached := ARRAY(SELECT DISTINCT u.name FROM unnest(upstream) AS u(name) WHERE u.name <> ALL (pulled));
    END LOOP;
    RETURN pulled;
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_pulled(jsonb, jsonb, text[], text, jsonb) TO authenticated;

COMMIT;
