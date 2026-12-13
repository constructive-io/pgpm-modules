-- Deploy schemas/function_resolution/procedures/graph_item_seed to pg
-- requires: schemas/function_resolution/schema

BEGIN;

-- graph_item_seed: the seed of one item of a core:forEach: an unsigned 32-bit
-- hash of the authored seed and the item's position. It is the hash @fbp/spec
-- computes (itemSeed), so seeded variation is the same wherever a graph runs.
-- Every step is taken modulo 2^32, as 32-bit integer arithmetic.
CREATE FUNCTION function_resolution.graph_item_seed(
    seed bigint,
    index integer
) RETURNS bigint AS $$
    WITH key AS (
        SELECT mod(
            (mod(mod(graph_item_seed.seed, 4294967296) + 4294967296, 4294967296)
                # mod(mod(mod(floor(graph_item_seed.seed / 4294967296::numeric), 4294967296) + 4294967296, 4294967296) * 2654435761, 4294967296)::bigint)
            + mod(graph_item_seed.index::numeric * 2654435761, 4294967296)::bigint,
            4294967296
        ) AS n
    ), first AS (
        SELECT mod((n # (n >> 16))::numeric * 2146121005, 4294967296)::bigint AS n FROM key
    ), second AS (
        SELECT mod((n # (n >> 15))::numeric * 2221713035, 4294967296)::bigint AS n FROM first
    )
    SELECT n # (n >> 16) FROM second;
$$ LANGUAGE sql IMMUTABLE;


COMMIT;
