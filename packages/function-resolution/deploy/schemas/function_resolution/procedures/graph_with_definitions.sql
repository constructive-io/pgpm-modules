-- Deploy schemas/function_resolution/procedures/graph_with_definitions to pg
-- requires: schemas/function_resolution/schema
-- requires: schemas/function_resolution/procedures/graph_definition_key

BEGIN;

-- graph_with_definitions: a subnet's or stored definition's graph, carrying the
-- definitions of the graph that holds it as well as its own, so a node inside
-- it can be an instance of either. Its own definition wins over an outer one of
-- the same category and name.
CREATE FUNCTION function_resolution.graph_with_definitions(
    graph jsonb,
    definitions jsonb
) RETURNS jsonb AS $$
    SELECT graph_with_definitions.graph || jsonb_build_object('definitions', COALESCE((
        SELECT jsonb_agg(d.value ORDER BY d.own, d.ordinality)
        FROM (
            SELECT o.value, o.ordinality, false AS own
            FROM jsonb_array_elements(graph_with_definitions.definitions) WITH ORDINALITY AS o
            WHERE function_resolution.graph_definition_key(o.value) NOT IN (
                SELECT function_resolution.graph_definition_key(i.value)
                FROM jsonb_array_elements(COALESCE(graph_with_definitions.graph -> 'definitions', '[]'::jsonb)) AS i
            )
            UNION ALL
            SELECT i.value, i.ordinality, true
            FROM jsonb_array_elements(COALESCE(graph_with_definitions.graph -> 'definitions', '[]'::jsonb)) WITH ORDINALITY AS i
        ) AS d
    ), '[]'::jsonb));
$$ LANGUAGE sql IMMUTABLE;

COMMIT;
