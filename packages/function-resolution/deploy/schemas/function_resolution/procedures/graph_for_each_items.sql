-- Deploy schemas/function_resolution/procedures/graph_for_each_items to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_boundary_name
-- requires: schemas/function_resolution/procedures/graph_item_seed

BEGIN;

-- graph_for_each_items: what each run of a core:forEach starts with, one entry
-- per item of its list, in order. It follows @fbp/spec, so a graph gives the
-- same result here and in the editor.
--
--   graph   the graph the node holds: {"nodes": [...]}
--   inputs  the values its inputs take; "items" is the list it runs over, the
--           rest are the same for every item
--   props   the values set on the node, references followed
--
-- Each run takes those other inputs plus "item", "index", "total", "key" and, when the
-- node sets a seed, "seed". Its promoted parameters take the value at the path
-- the node's "bind" names for them, else the item's field of that name, else
-- that field of the item's "attributes", else the value set on the node; a
-- null counts as no value. "seed", "key" and "bind" are the node's own.
--
-- Returns {"items": [{"inputs": {...}, "props": {...}}]}, or {"error": text}
-- naming what is wrong. With nothing to run it returns {"outputs": {...}},
-- what the node gives: an empty list on every output port for an empty list,
-- no value at all when "items" took none.
CREATE FUNCTION function_resolution.graph_for_each_items(
    graph jsonb,
    inputs jsonb,
    props jsonb
) RETURNS jsonb AS $$
DECLARE
    key_path text[] := string_to_array(NULLIF(graph_for_each_items.props ->> 'key', ''), '.');
    bind jsonb := COALESCE(graph_for_each_items.props -> 'bind', '{}'::jsonb);
    seed jsonb := graph_for_each_items.props -> 'seed';
    items jsonb := graph_for_each_items.inputs -> 'items';
    shared jsonb := graph_for_each_items.inputs - 'items';
    nodes jsonb := CASE WHEN jsonb_typeof(graph_for_each_items.graph -> 'nodes') = 'array' THEN graph_for_each_items.graph -> 'nodes' ELSE '[]'::jsonb END;
    total int;
    parameters text[];
    item jsonb;
    index int;
    key jsonb;
    keys text[] := ARRAY[]::text[];
    run_inputs jsonb;
    runs jsonb := '[]'::jsonb;
BEGIN
    IF items IS NULL THEN
        RETURN jsonb_build_object('outputs', '{}'::jsonb);
    END IF;
    IF jsonb_typeof(items) <> 'array' THEN
        RETURN jsonb_build_object('error', 'items must be an array');
    END IF;
    IF seed IS NOT NULL AND (jsonb_typeof(seed) <> 'number' OR seed::numeric <> trunc(seed::numeric) OR abs(seed::numeric) > 9007199254740991) THEN
        RETURN jsonb_build_object('error', 'seed must be a safe integer');
    END IF;
    total := jsonb_array_length(items);
    parameters := ARRAY(
        SELECT DISTINCT function_resolution.graph_boundary_name(n.value)
        FROM jsonb_array_elements(nodes) AS n
        WHERE n.value ->> 'type' = 'core:graphProp'
    );
    IF parameters && ARRAY['seed', 'key', 'bind'] THEN
        RETURN jsonb_build_object('error', 'a promoted parameter is named like one of the node''s own props (seed, key, bind)');
    END IF;
    IF total = 0 THEN
        RETURN jsonb_build_object('outputs', COALESCE((
            SELECT jsonb_object_agg(COALESCE(function_resolution.graph_boundary_name(n.value), n.value ->> 'name'), '[]'::jsonb)
            FROM jsonb_array_elements(nodes) AS n
            WHERE n.value ->> 'type' = 'core:graphOutput'
        ), '{}'::jsonb));
    END IF;

    FOR item, index IN SELECT i.value, i.at - 1 FROM jsonb_array_elements(items) WITH ORDINALITY AS i(value, at) ORDER BY i.at LOOP
        key := CASE WHEN key_path IS NULL THEN to_jsonb(index::text) ELSE item #> key_path END;
        IF key IS NULL OR jsonb_typeof(key) NOT IN ('string', 'number') THEN
            RETURN jsonb_build_object('error', format('item %s: has no string or number at key path "%s"', index, graph_for_each_items.props ->> 'key'));
        END IF;
        IF (key #>> '{}') = ANY (keys) THEN
            RETURN jsonb_build_object('error', format('item %s: key "%s" appears more than once at key path "%s"', index, key #>> '{}', graph_for_each_items.props ->> 'key'));
        END IF;
        keys := keys || (key #>> '{}');
        run_inputs := shared || jsonb_build_object('item', item, 'index', index, 'total', total, 'key', key #>> '{}');
        IF seed IS NOT NULL THEN
            run_inputs := run_inputs || jsonb_build_object('seed', function_resolution.graph_item_seed(seed::numeric::bigint, index));
        END IF;
        runs := runs || jsonb_build_array(jsonb_build_object(
            'inputs', run_inputs,
            'props', COALESCE((
                SELECT jsonb_object_agg(p.name, p.value)
                FROM (
                    SELECT parameter.name, COALESCE(
                        NULLIF(CASE
                            WHEN bind ? parameter.name THEN item #> string_to_array(bind ->> parameter.name, '.')
                            ELSE COALESCE(NULLIF(item -> parameter.name, 'null'::jsonb), CASE WHEN jsonb_typeof(item) = 'object' THEN item -> 'attributes' -> parameter.name END)
                        END, 'null'::jsonb),
                        NULLIF(graph_for_each_items.props -> parameter.name, 'null'::jsonb)
                    ) AS value
                    FROM unnest(parameters) AS parameter(name)
                ) AS p
                WHERE p.value IS NOT NULL
            ), '{}'::jsonb)
        ));
    END LOOP;
    RETURN jsonb_build_object('items', runs);
END;
$$ LANGUAGE plpgsql IMMUTABLE;


COMMIT;
