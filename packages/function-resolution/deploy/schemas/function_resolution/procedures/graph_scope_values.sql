-- Deploy schemas/function_resolution/procedures/graph_scope_values to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_resolve_value

BEGIN;

-- graph_scope_values: the values of every reference that leaves a subnet,
-- keyed by its absolute target ('/a/b' or '/a/b.prop'), resolved in the scope
-- that holds the subnet node. A subnet runs as its own execution, so these are
-- captured when it starts and handed to it as scope.values. Only the nodes
-- that run hold references that are read (function_resolution.graph_pulled),
-- and of their props only the ones that are read
-- (function_resolution.graph_read_props); both are created after this
-- function and looked up when it is called, as is graph_definition.
--
--   inner_nodes  the nodes found at inner_path, somewhere inside the subnet
--   inner_edges  the edges between them
--   subnet_path  the subnet's own path: a target under it stays inside
--   context      the context of those nodes
--   definitions  the definitions the graph carries
--   subnet_nodes the nodes found at subnet_path, the subnet's own
--
-- Returns {"ready": true, "values": {...}}, or {"ready": false} while a
-- referenced node is still running.
CREATE FUNCTION function_resolution.graph_scope_values(
    inner_nodes jsonb,
    inner_edges jsonb,
    inner_path text[],
    subnet_path text[],
    scope jsonb,
    nodes jsonb,
    outputs jsonb,
    context text,
    definitions jsonb,
    subnet_nodes jsonb
) RETURNS jsonb AS $$
DECLARE
    node jsonb;
    prop jsonb;
    target jsonb;
    path text[];
    key text;
    resolved jsonb;
    captured jsonb := '{}'::jsonb;
    pulled text[];
    -- The props read by reference, each a node path with the prop's name last.
    reads jsonb := '[]'::jsonb;
    read_path text[];
    level jsonb;
    position int := 0;
    depth int;
BEGIN
    IF jsonb_typeof(graph_scope_values.inner_nodes) IS DISTINCT FROM 'array' THEN
        RETURN jsonb_build_object('ready', true, 'values', captured);
    END IF;
    pulled := function_resolution.graph_pulled(graph_scope_values.inner_nodes, graph_scope_values.inner_edges, graph_scope_values.inner_path, graph_scope_values.context, graph_scope_values.definitions);
    FOR node IN SELECT n.value FROM jsonb_array_elements(graph_scope_values.inner_nodes) AS n WHERE n.value ->> 'name' = ANY (pulled) LOOP
        FOR prop IN
            SELECT p.value
            FROM jsonb_array_elements(function_resolution.graph_read_props(node, graph_scope_values.inner_edges, CASE
                WHEN node ->> 'type' IN ('core:subnet', 'core:forEach') THEN NULL
                ELSE function_resolution.graph_definition(graph_scope_values.definitions, node, NULL, graph_scope_values.context)
            END)) AS p
        LOOP
            -- A boundary default is plain data, never a reference.
            CONTINUE WHEN prop ->> 'name' = 'default' AND node ->> 'type' IN ('core:graphInput', 'core:graphProp');
            reads := reads || jsonb_build_array(jsonb_build_object('at', to_jsonb(graph_scope_values.inner_path), 'value', prop -> 'value'));
        END LOOP;
        IF node ? 'nodes' THEN
            resolved := function_resolution.graph_scope_values(node -> 'nodes', node -> 'edges', graph_scope_values.inner_path || (node ->> 'name'), graph_scope_values.subnet_path, graph_scope_values.scope, graph_scope_values.nodes, graph_scope_values.outputs, COALESCE(NULLIF(node ->> 'context', ''), graph_scope_values.context), graph_scope_values.definitions, graph_scope_values.subnet_nodes);
            IF NOT (resolved -> 'ready')::boolean THEN
                RETURN jsonb_build_object('ready', false);
            END IF;
            captured := captured || (resolved -> 'values');
        END IF;
    END LOOP;
    -- A value that refers to a prop inside the subnet ('./d.value') reads that
    -- one prop, whether or not its node runs, so the prop's own value is read
    -- in turn, where its node sits.
    WHILE position < jsonb_array_length(reads) LOOP
        read_path := ARRAY(SELECT jsonb_array_elements_text(reads -> position -> 'at'));
        target := function_resolution.graph_ref_target(read_path, reads -> position -> 'value');
        position := position + 1;
        CONTINUE WHEN target IS NULL;
        path := ARRAY(SELECT jsonb_array_elements_text(target -> 'path'));
        IF path[1:cardinality(graph_scope_values.subnet_path)] = graph_scope_values.subnet_path
            AND cardinality(path) > cardinality(graph_scope_values.subnet_path) THEN
            CONTINUE WHEN target ->> 'prop' IS NULL;
            level := graph_scope_values.subnet_nodes;
            node := NULL;
            FOR depth IN cardinality(graph_scope_values.subnet_path) + 1 .. cardinality(path) LOOP
                node := (SELECT n.value FROM jsonb_array_elements(level) AS n WHERE jsonb_typeof(level) = 'array' AND n.value ->> 'name' = path[depth] LIMIT 1);
                level := node -> 'nodes';
            END LOOP;
            CONTINUE WHEN node IS NULL
                OR (target ->> 'prop' = 'default' AND node ->> 'type' IN ('core:graphInput', 'core:graphProp'));
            prop := jsonb_build_object('at', to_jsonb(path[1:cardinality(path) - 1]), 'value', (
                SELECT p.value -> 'value' FROM jsonb_array_elements(node -> 'props') AS p
                WHERE jsonb_typeof(node -> 'props') = 'array' AND p.value ->> 'name' = target ->> 'prop' LIMIT 1
            ));
            IF NOT EXISTS (SELECT 1 FROM jsonb_array_elements(reads) AS r WHERE r.value = prop) THEN
                reads := reads || jsonb_build_array(prop);
            END IF;
            CONTINUE;
        END IF;
        key := '/' || array_to_string(path, '/') || COALESCE('.' || (target ->> 'prop'), '');
        resolved := function_resolution.graph_resolve_value(jsonb_build_object('ref', key), graph_scope_values.scope, graph_scope_values.nodes, graph_scope_values.outputs);
        IF NOT (resolved -> 'ready')::boolean THEN
            RETURN jsonb_build_object('ready', false);
        END IF;
        captured := captured || jsonb_build_object(key, resolved);
    END LOOP;
    RETURN jsonb_build_object('ready', true, 'values', captured);
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
