-- Deploy schemas/function_resolution/procedures/graph_definitions to pg

-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_definition_key

BEGIN;

-- graph_definitions: the one table of definitions a flow graph is stored with.
-- A definition's own graph may carry definitions too; they are moved up into
-- the table, however deep, and the graph is stored without them.
--
-- A definition's identity is its context, category and name, none of them
-- empty or containing ':', '/' or whitespace: ':' joins a category to a name
-- in a node type and '/' separates the names in a node path. The same
-- definition met twice is kept once; two different definitions with one
-- identity are an error. The 'core' category belongs to the format's own
-- structural types, so no definition may be in it.
CREATE FUNCTION function_resolution.graph_definitions(
    graph jsonb
) RETURNS jsonb AS $$
DECLARE
    definitions jsonb := '[]'::jsonb;
    item jsonb;
    duplicate text;
BEGIN
    FOR item IN SELECT d.value FROM jsonb_array_elements(COALESCE(graph_definitions.graph -> 'definitions', '[]'::jsonb)) AS d LOOP
        IF EXISTS (
            SELECT 1 FROM unnest(ARRAY['context', 'category', 'name']) AS part
            WHERE COALESCE(item ->> part, '') !~ '^[^:/\s]+$'
        ) OR item ->> 'category' = 'core' THEN
            PERFORM errors.raise_error('GRAPH_DEFINITION_INVALID', jsonb_build_object(
                'context', item -> 'context', 'category', item -> 'category', 'name', item -> 'name'
            ), 'public');
        END IF;
        definitions := definitions
            || jsonb_build_array(CASE WHEN item ? 'graph' THEN item || jsonb_build_object('graph', (item -> 'graph') - 'definitions') ELSE item END)
            || function_resolution.graph_definitions(COALESCE(item -> 'graph', '{}'::jsonb));
    END LOOP;

    SELECT COALESCE(jsonb_agg(d.value ORDER BY d.first), '[]'::jsonb) INTO definitions
    FROM (
        SELECT e.value, min(e.ordinality) AS first
        FROM jsonb_array_elements(definitions) WITH ORDINALITY AS e
        GROUP BY e.value
    ) AS d;

    SELECT function_resolution.graph_definition_key(d.value) INTO duplicate
    FROM jsonb_array_elements(definitions) AS d
    GROUP BY 1
    HAVING count(*) > 1
    LIMIT 1;
    IF duplicate IS NOT NULL THEN
        PERFORM errors.raise_error('GRAPH_DEFINITION_DUPLICATE', jsonb_build_object('definition', duplicate), 'public');
    END IF;

    RETURN definitions;
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its argument. Importing a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_definitions(jsonb) TO authenticated;

COMMIT;
