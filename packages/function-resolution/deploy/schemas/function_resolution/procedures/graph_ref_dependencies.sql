-- Deploy schemas/function_resolution/procedures/graph_ref_dependencies to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_ref_target
-- requires: schemas/function_resolution/procedures/graph_ref_reads
-- requires: schemas/function_resolution/procedures/graph_definition
-- requires: schemas/function_resolution/procedures/graph_read_props

BEGIN;

-- graph_ref_dependencies: the sibling nodes one node waits on through the
-- references it holds, for finding cycles.
--
-- A reference held inside an inline subnet by a node that runs
-- (function_resolution.graph_pulled, created after this function and looked
-- up when it is called) is a dependency of that subnet: to produce its
-- outputs the subnet reads what those nodes refer to. Only the props that are
-- read count (function_resolution.graph_read_props).
-- The "default" of a core:graphInput or core:graphProp is plain data, never a
-- reference.
--
--   holder       the node, a subnet carrying its own "nodes" and "edges"
--   holder_path  where it lives
--   wires        the edges of the graph it lives in
--   context      the context of that graph
--   scope_path   where `nodes`, the nodes being checked, live
--
-- Returns what graph_ref_reads returns, over every reference the node holds.
CREATE FUNCTION function_resolution.graph_ref_dependencies(
    holder jsonb,
    holder_path text[],
    wires jsonb,
    context text,
    scope_path text[],
    nodes jsonb,
    definitions jsonb
) RETURNS jsonb AS $$
DECLARE
    is_subnet boolean := graph_ref_dependencies.holder ->> 'type' IN ('core:subnet', 'core:forEach');
    prop jsonb;
    child jsonb;
    definition jsonb;
    reads jsonb;
    waits_on jsonb := '[]'::jsonb;
    inner_path text[];
    inner_context text;
    pulled text[];
BEGIN
    IF NOT is_subnet THEN
        definition := function_resolution.graph_definition(graph_ref_dependencies.definitions, graph_ref_dependencies.holder, NULL, graph_ref_dependencies.context);
    END IF;
    FOR prop IN
        SELECT p.value
        FROM jsonb_array_elements(function_resolution.graph_read_props(graph_ref_dependencies.holder, graph_ref_dependencies.wires, definition)) AS p
    LOOP
        CONTINUE WHEN prop ->> 'name' = 'default' AND graph_ref_dependencies.holder ->> 'type' IN ('core:graphInput', 'core:graphProp');
        CONTINUE WHEN function_resolution.graph_ref_target(graph_ref_dependencies.holder_path, prop -> 'value', false) IS NULL;
        reads := function_resolution.graph_ref_reads(prop -> 'value', graph_ref_dependencies.holder_path, graph_ref_dependencies.scope_path, graph_ref_dependencies.nodes);
        IF reads ? 'cycle' THEN
            RETURN reads;
        END IF;
        waits_on := waits_on || (reads -> 'nodes');
    END LOOP;

    IF is_subnet AND jsonb_typeof(graph_ref_dependencies.holder -> 'nodes') = 'array' THEN
        inner_path := graph_ref_dependencies.holder_path || (graph_ref_dependencies.holder ->> 'name');
        inner_context := COALESCE(NULLIF(graph_ref_dependencies.holder ->> 'context', ''), graph_ref_dependencies.context);
        pulled := function_resolution.graph_pulled(graph_ref_dependencies.holder -> 'nodes', graph_ref_dependencies.holder -> 'edges', inner_path, inner_context, graph_ref_dependencies.definitions);
        FOR child IN SELECT n.value FROM jsonb_array_elements(graph_ref_dependencies.holder -> 'nodes') AS n WHERE n.value ->> 'name' = ANY (pulled) LOOP
            reads := function_resolution.graph_ref_dependencies(
                child,
                inner_path,
                graph_ref_dependencies.holder -> 'edges',
                inner_context,
                graph_ref_dependencies.scope_path,
                graph_ref_dependencies.nodes,
                graph_ref_dependencies.definitions
            );
            IF reads ? 'cycle' THEN
                RETURN reads;
            END IF;
            waits_on := waits_on || (reads -> 'nodes');
        END LOOP;
    END IF;
    RETURN jsonb_build_object('nodes', waits_on);
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_ref_dependencies(jsonb, text[], jsonb, text, text[], jsonb, jsonb) TO authenticated;

COMMIT;
