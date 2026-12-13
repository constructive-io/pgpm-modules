-- Deploy schemas/function_resolution/procedures/graph_ref_target to pg
-- requires: schemas/function_resolution/schema
-- requires: errors:schemas/errors/procedures/raise_error

BEGIN;

-- graph_ref_target: where a flow-graph prop reference points.
--
-- A prop takes its value from another node when the value is {"ref": "<path>"}.
-- The path is absolute ('/pricing/prop_rate') or relative to the scope of the
-- node holding the prop ('./prop_rate' is a sibling, '../prop_rate' is one
-- scope up); a '.prop' suffix names one prop of the target ('/camera.focus').
-- Returns {"path": [segments...], "prop": name | null}, or NULL when the value
-- is not a reference. A reference that climbs above the root raises; with
-- `strict` off it is NULL instead, for a caller that only asks what a
-- reference reads inside the graph it was given.
CREATE FUNCTION function_resolution.graph_ref_target(
    scope_path text[],
    value jsonb,
    strict boolean DEFAULT true
) RETURNS jsonb AS $$
DECLARE
    ref text;
    last text;
    prop text;
    dot int;
    segments text[];
    part text;
BEGIN
    IF jsonb_typeof(graph_ref_target.value) IS DISTINCT FROM 'object'
        OR jsonb_typeof(graph_ref_target.value -> 'ref') IS DISTINCT FROM 'string'
        OR (SELECT count(*) FROM jsonb_object_keys(graph_ref_target.value)) <> 1 THEN
        RETURN NULL;
    END IF;

    ref := graph_ref_target.value ->> 'ref';
    last := substring(ref FROM '[^/]*$');
    IF last NOT IN ('.', '..') THEN
        dot := length(last) - position('.' IN reverse(last)) + 1;
        IF position('.' IN last) > 0 AND dot > 1 THEN
            prop := substr(last, dot + 1);
            ref := left(ref, length(ref) - length(last)) || left(last, dot - 1);
        END IF;
    END IF;

    segments := CASE WHEN left(ref, 1) = '/' THEN '{}'::text[] ELSE COALESCE(graph_ref_target.scope_path, '{}'::text[]) END;
    FOREACH part IN ARRAY string_to_array(ref, '/') LOOP
        IF part IN ('', '.') THEN
            CONTINUE;
        ELSIF part = '..' THEN
            IF cardinality(segments) = 0 THEN
                IF NOT graph_ref_target.strict THEN
                    RETURN NULL;
                END IF;
                PERFORM errors.raise_error('GRAPH_REF_ABOVE_ROOT', jsonb_build_object('ref', graph_ref_target.value ->> 'ref'), 'public');
            END IF;
            segments := segments[1:cardinality(segments) - 1];
        ELSE
            segments := segments || part;
        END IF;
    END LOOP;

    RETURN jsonb_build_object('path', to_jsonb(segments), 'prop', prop);
END;
$$ LANGUAGE plpgsql STABLE;

-- Pure: reads only its arguments. Validating a graph runs as the caller.
GRANT EXECUTE ON FUNCTION function_resolution.graph_ref_target(text[], jsonb, boolean) TO authenticated;

COMMIT;
