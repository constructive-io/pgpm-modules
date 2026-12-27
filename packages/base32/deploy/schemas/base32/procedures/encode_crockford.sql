-- Deploy schemas/base32/procedures/encode_crockford to pg

-- requires: schemas/base32/schema

BEGIN;

CREATE FUNCTION base32.encode_crockford(
  input bytea,
  grouped boolean DEFAULT false
) returns text as $$
DECLARE
  alphabet constant text = '0123456789ABCDEFGHJKMNPQRSTVWXYZ';
  output text[] = ARRAY[]::text[];
  buffer int = 0;
  bits int = 0;
  i int;
  encoded text;
BEGIN
  FOR i IN 0 .. octet_length(input) - 1 LOOP
    buffer = (buffer << 8) | get_byte(input, i);
    bits = bits + 8;
    WHILE bits >= 5 LOOP
      bits = bits - 5;
      output = array_append(output, substr(alphabet, ((buffer >> bits) & 31) + 1, 1));
    END LOOP;
    buffer = buffer & ((1 << bits) - 1);
  END LOOP;

  IF bits > 0 THEN
    output = array_append(output, substr(alphabet, (buffer << (5 - bits)) + 1, 1));
  END IF;

  encoded = array_to_string(output, '');
  IF grouped THEN
    RETURN regexp_replace(encoded, '(.{4})(?=.)', E'\\1-', 'g');
  END IF;
  RETURN encoded;
END;
$$
LANGUAGE 'plpgsql' IMMUTABLE STRICT;

COMMIT;
