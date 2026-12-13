-- Deploy schemas/function_resolution/procedures/graph_ref_cycle to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_ref_dependencies
-- requires: schemas/function_resolution/procedures/graph_level
-- requires: schemas/function_resolution/procedures/graph_pulled
-- requires: schemas/function_resolution/procedures/graph_definition

BEGIN;

-- graph_ref_cycle: a cycle in what the nodes of one graph wait on, in the graph
-- itself or in a graph that runs inside it, or NULL.
--
-- A node waits on the nodes wired into it and on the nodes its props refer
-- to, so a reference can close a cycle no edge shows: a prop that refers to
-- the subnet enclosing it, or to a node fed by the node holding it. Such a
-- graph would wait on itself for ever.
--
--   nodes        {name: node} for the nodes of the graph
--   edges        its edges
--   subnets      {name: {"graph": {"nodes", "edges"}}} for its inline subnets
--   definitions  the definitions it carries
--   scope        where the graph sits ({"path": [...]}), NULL at the root
--   context      its context
--   prop_cycles  also report a prop whose references lead back to itself
--   subnet       the graph is a running subnet: only its nodes that run count
--                (function_resolution.graph_pulled)
--
-- Returns the node names in data-flow order, ending on the one it starts
-- with; for a prop that leads back to itself, the one "/path.prop".
CREATE FUNCTION function_resolution.graph_ref_cycle(
    nodes jsonb,
    edges jsonb,
    subnets jsonb,
    definitions jsonb,
    scope jsonb,
    context text,
    prop_cycles boolean DEFAULT false,
    subnet boolean DEFAULT false
) RETURNS text[] AS $$
DECLARE
    graphs jsonb := jsonb_build_array(jsonb_build_object(
        'nodes', function_resolution.graph_level(graph_ref_cycle.nodes, graph_ref_cycle.subnets),
        'edges', graph_ref_cycle.edges,
        'path', COALESCE(graph_ref_cycle.scope -> 'path', '[]'::jsonb),
        'context', graph_ref_cycle.context,
        'subnet', graph_ref_cycle.subnet,
        'within', '[]'::jsonb
    ));
    position int := 0;
    graph jsonb;
    graph_path text[];
    every jsonb;
    level jsonb;
    pulled text[];
    node jsonb;
    definition jsonb;
    reads jsonb;
    srcs text[];
    dsts text[];
    remaining text[];
    free text[];
    current text;
    walk text[];
BEGIN
    -- The graph, then every graph that runs inside it: its inline subnets and
    -- the graphs of the definitions its nodes are instances of.
    WHILE position < jsonb_array_length(graphs) LOOP
        graph := graphs -> position;
        position := position + 1;
        graph_path := ARRAY(SELECT jsonb_array_elements_text(graph -> 'path'));
        every := CASE WHEN jsonb_typeof(graph -> 'nodes') = 'array' THEN graph -> 'nodes' ELSE '[]'::jsonb END;
        level := every;
        IF (graph -> 'subnet')::boolean THEN
            pulled := function_resolution.graph_pulled(every, graph -> 'edges', graph_path, graph ->> 'context', graph_ref_cycle.definitions);
            level := COALESCE((SELECT jsonb_agg(n.value) FROM jsonb_array_elements(every) AS n WHERE n.value ->> 'name' = ANY (pulled)), '[]'::jsonb);
        END IF;

        SELECT COALESCE(array_agg(e.value -> 'src' ->> 'node'), '{}'), COALESCE(array_agg(e.value -> 'dst' ->> 'node'), '{}') INTO srcs, dsts
        FROM jsonb_array_elements(CASE WHEN jsonb_typeof(graph -> 'edges') = 'array' THEN graph -> 'edges' ELSE '[]'::jsonb END) AS e
        WHERE e.value -> 'src' ->> 'node' IS NOT NULL AND e.value -> 'dst' ->> 'node' IS NOT NULL;

        -- A node that runs may read a prop of one that does not, so what it
        -- waits on is looked up among every node of the graph.
        FOR node IN SELECT n.value FROM jsonb_array_elements(level) AS n LOOP
            reads := function_resolution.graph_ref_dependencies(node, graph_path, graph -> 'edges', graph ->> 'context', graph_path, every, graph_ref_cycle.definitions);
            IF reads ? 'cycle' THEN
                IF graph_ref_cycle.prop_cycles THEN
                    RETURN ARRAY[reads ->> 'cycle'];
                END IF;
                CONTINUE;
            END IF;
            SELECT srcs || COALESCE(array_agg(r.value), '{}'), dsts || COALESCE(array_agg(node ->> 'name'), '{}') INTO srcs, dsts
            FROM jsonb_array_elements_text(reads -> 'nodes') AS r(value);
        END LOOP;

        -- Set aside every node that waits on nothing left; what cannot be set aside waits on a cycle.
        remaining := ARRAY(SELECT n.value ->> 'name' FROM jsonb_array_elements(level) AS n);
        LOOP
            free := ARRAY(
                SELECT r.name FROM unnest(remaining) AS r(name)
                WHERE NOT EXISTS (SELECT 1 FROM unnest(srcs, dsts) AS e(src, dst) WHERE e.dst = r.name AND e.src = ANY (remaining))
            );
            EXIT WHEN cardinality(free) = 0;
            remaining := ARRAY(SELECT r.name FROM unnest(remaining) AS r(name) WHERE r.name <> ALL (free));
        END LOOP;

        IF cardinality(remaining) > 0 THEN
            -- Walk back along what each node waits on until a node comes round again.
            current := (SELECT min(r.name) FROM unnest(remaining) AS r(name));
            walk := ARRAY[current];
            LOOP
                current := (SELECT min(e.src) FROM unnest(srcs, dsts) AS e(src, dst) WHERE e.dst = current AND e.src = ANY (remaining));
                EXIT WHEN current = ANY (walk);
                walk := walk || current;
            END LOOP;
            walk := walk[array_position(walk, current):];
            RETURN current || ARRAY(SELECT w.name FROM unnest(walk) WITH ORDINALITY AS w(name, at) ORDER BY w.at DESC);
        END IF;

        FOR node IN SELECT n.value FROM jsonb_array_elements(level) AS n LOOP
            IF jsonb_typeof(node -> 'nodes') = 'array' THEN
                graphs := graphs || jsonb_build_array(jsonb_build_object(
                    'nodes', node -> 'nodes',
                    'edges', node -> 'edges',
                    'path', to_jsonb(graph_path || (node ->> 'name')),
                    'context', COALESCE(NULLIF(node ->> 'context', ''), graph ->> 'context'),
                    'subnet', true,
                    'within', graph -> 'within'
                ));
                CONTINUE;
            END IF;
            definition := function_resolution.graph_definition(graph_ref_cycle.definitions, node, NULL, graph ->> 'context');
            -- A definition's graph runs at its own root. One already being walked
            -- is not walked again inside itself.
            CONTINUE WHEN jsonb_typeof(definition -> 'graph' -> 'nodes') IS DISTINCT FROM 'array'
                OR (graph -> 'within') ? function_resolution.graph_definition_key(definition);
            graphs := graphs || jsonb_build_array(jsonb_build_object(
                'nodes', definition -> 'graph' -> 'nodes',
                'edges', definition -> 'graph' -> 'edges',
                'path', '[]'::jsonb,
                'context', COALESCE(NULLIF(definition -> 'graph' ->> 'context', ''), definition ->> 'context', graph ->> 'context'),
                'subnet', true,
                'within', (graph -> 'within') || to_jsonb(function_resolution.graph_definition_key(definition))
            ));
        END LOOP;
    END LOOP;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_ref_cycle(jsonb, jsonb, jsonb, jsonb, jsonb, text, boolean, boolean) TO authenticated;

COMMIT;
