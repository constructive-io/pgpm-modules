-- Deploy schemas/function_resolution/procedures/graph_ref_reads to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_ref_target

BEGIN;

-- graph_ref_reads: the sibling nodes a prop value reads, for finding cycles.
--
--   value       the stored prop value
--   holder_path where the node holding it lives
--   scope_path  where `nodes` live
--   nodes       the nodes of that scope, each subnet carrying its own "nodes"
--
-- A reference to a node of the scope reads that node; one that leaves the
-- graph reads none of its nodes. A reference to a prop
-- reads whatever that prop refers to, followed prop by prop; the "default" of
-- a core:graphInput or core:graphProp is plain data and reads nothing. Returns
-- {"nodes": [name, ...]}, with "cycle": "/path.prop" when the props lead back
-- to one already read.
CREATE FUNCTION function_resolution.graph_ref_reads(
    value jsonb,
    holder_path text[],
    scope_path text[],
    nodes jsonb,
    seen text[] DEFAULT '{}'
) RETURNS jsonb AS $$
DECLARE
    target jsonb := function_resolution.graph_ref_target(graph_ref_reads.holder_path, graph_ref_reads.value, false);
    path text[];
    owner text[];
    prop text;
    key text;
    level jsonb := graph_ref_reads.nodes;
    target_node jsonb;
    depth int := cardinality(graph_ref_reads.scope_path);
BEGIN
    IF target IS NULL THEN
        RETURN jsonb_build_object('nodes', '[]'::jsonb);
    END IF;
    path := ARRAY(SELECT jsonb_array_elements_text(target -> 'path'));
    owner := path[1:cardinality(path) - 1];
    prop := target ->> 'prop';

    IF prop IS NULL THEN
        IF cardinality(path) > 0 AND owner = graph_ref_reads.scope_path AND EXISTS (
            SELECT 1 FROM jsonb_array_elements(graph_ref_reads.nodes) AS n WHERE n.value ->> 'name' = path[cardinality(path)]
        ) THEN
            RETURN jsonb_build_object('nodes', jsonb_build_array(path[cardinality(path)]));
        END IF;
        RETURN jsonb_build_object('nodes', '[]'::jsonb);
    END IF;

    key := '/' || array_to_string(path, '/') || '.' || prop;
    IF key = ANY (graph_ref_reads.seen) THEN
        RETURN jsonb_build_object('nodes', '[]'::jsonb, 'cycle', key);
    END IF;
    IF cardinality(path) <= depth OR path[1:depth] <> graph_ref_reads.scope_path THEN
        RETURN jsonb_build_object('nodes', '[]'::jsonb);
    END IF;
    FOR i IN depth + 1..cardinality(path) LOOP
        target_node := (
            SELECT n.value
            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(level) = 'array' THEN level ELSE '[]'::jsonb END) AS n
            WHERE n.value ->> 'name' = path[i]
            LIMIT 1
        );
        IF target_node IS NULL THEN
            RETURN jsonb_build_object('nodes', '[]'::jsonb);
        END IF;
        level := target_node -> 'nodes';
    END LOOP;
    IF prop = 'default' AND target_node ->> 'type' IN ('core:graphInput', 'core:graphProp') THEN
        RETURN jsonb_build_object('nodes', '[]'::jsonb);
    END IF;
    RETURN function_resolution.graph_ref_reads(
        (
            SELECT p.value -> 'value'
            FROM jsonb_array_elements(CASE WHEN jsonb_typeof(target_node -> 'props') = 'array' THEN target_node -> 'props' ELSE '[]'::jsonb END) AS p
            WHERE p.value ->> 'name' = prop
            LIMIT 1
        ),
        owner,
        graph_ref_reads.scope_path,
        graph_ref_reads.nodes,
        graph_ref_reads.seen || key
    );
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_ref_reads(jsonb, text[], text[], jsonb, text[]) TO authenticated;

COMMIT;
