-- Deploy schemas/function_resolution/procedures/graph_scope_values to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_resolve_value

BEGIN;

-- graph_scope_values: the values of every reference that leaves a subnet,
-- keyed by its absolute target ('/a/b' or '/a/b.prop'), resolved in the scope
-- that holds the subnet node. A subnet runs as its own execution, so these are
-- captured when it starts and handed to it as scope.values.
--
--   inner_nodes  the nodes found at inner_path, somewhere inside the subnet
--   subnet_path  the subnet's own path: a target under it stays inside
--
-- Returns {"ready": true, "values": {...}}, or {"ready": false} while a
-- referenced node is still running.
CREATE FUNCTION function_resolution.graph_scope_values(
    inner_nodes jsonb,
    inner_path text[],
    subnet_path text[],
    scope jsonb,
    nodes jsonb,
    outputs jsonb
) RETURNS jsonb AS $$
DECLARE
    node jsonb;
    prop jsonb;
    target jsonb;
    path text[];
    key text;
    resolved jsonb;
    captured jsonb := '{}'::jsonb;
BEGIN
    IF jsonb_typeof(graph_scope_values.inner_nodes) IS DISTINCT FROM 'array' THEN
        RETURN jsonb_build_object('ready', true, 'values', captured);
    END IF;
    FOR node IN SELECT n.value FROM jsonb_array_elements(graph_scope_values.inner_nodes) AS n LOOP
        IF jsonb_typeof(node -> 'props') = 'array' THEN
            FOR prop IN SELECT p.value FROM jsonb_array_elements(node -> 'props') AS p LOOP
                target := function_resolution.graph_ref_target(graph_scope_values.inner_path, prop -> 'value');
                IF target IS NULL THEN
                    CONTINUE;
                END IF;
                path := ARRAY(SELECT jsonb_array_elements_text(target -> 'path'));
                IF path[1:cardinality(graph_scope_values.subnet_path)] = graph_scope_values.subnet_path
                    AND cardinality(path) > cardinality(graph_scope_values.subnet_path) THEN
                    CONTINUE;
                END IF;
                key := '/' || array_to_string(path, '/') || COALESCE('.' || (target ->> 'prop'), '');
                resolved := function_resolution.graph_resolve_value(jsonb_build_object('ref', key), graph_scope_values.scope, graph_scope_values.nodes, graph_scope_values.outputs);
                IF NOT (resolved -> 'ready')::boolean THEN
                    RETURN jsonb_build_object('ready', false);
                END IF;
                captured := captured || jsonb_build_object(key, resolved);
            END LOOP;
        END IF;
        IF node ? 'nodes' THEN
            resolved := function_resolution.graph_scope_values(node -> 'nodes', graph_scope_values.inner_path || (node ->> 'name'), graph_scope_values.subnet_path, graph_scope_values.scope, graph_scope_values.nodes, graph_scope_values.outputs);
            IF NOT (resolved -> 'ready')::boolean THEN
                RETURN jsonb_build_object('ready', false);
            END IF;
            captured := captured || (resolved -> 'values');
        END IF;
    END LOOP;
    RETURN jsonb_build_object('ready', true, 'values', captured);
END;
$$ LANGUAGE plpgsql STABLE;

COMMIT;
