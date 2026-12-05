-- Deploy schemas/function_resolution/procedures/graph_definition_key to pg

-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_definition_key: a flow-graph definition's identity as one string,
-- 'context:category:name'. It is what a stored definition is filed under, and
-- what a node's context and type ('category:name') are matched against.
CREATE FUNCTION function_resolution.graph_definition_key(
    definition jsonb
) RETURNS text AS $$
    SELECT (graph_definition_key.definition ->> 'context') || ':' || (graph_definition_key.definition ->> 'category') || ':' || (graph_definition_key.definition ->> 'name');
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its argument. Importing a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_definition_key(jsonb) TO authenticated;

COMMIT;
