-- Deploy schemas/function_resolution/procedures/graph_type_parts to pg

-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_type_parts: the {category, name} a flow-graph node type names.
-- A type is 'category:name'; a bare 'name' is in the 'core' category.
CREATE FUNCTION function_resolution.graph_type_parts(
    type text
) RETURNS text[] AS $$
    SELECT CASE
        WHEN position(':' IN graph_type_parts.type) > 0 THEN
            ARRAY[split_part(graph_type_parts.type, ':', 1), substr(graph_type_parts.type, position(':' IN graph_type_parts.type) + 1)]
        ELSE ARRAY['core', graph_type_parts.type]
    END;
$$ LANGUAGE sql IMMUTABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_type_parts(text) TO authenticated;

COMMIT;
