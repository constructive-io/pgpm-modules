import { getConnections, PgTestClient } from 'pgsql-test';

let pg: PgTestClient;
let teardown: () => Promise<void>;

beforeAll(async () => {
  ({ pg, teardown } = await getConnections());
});

afterAll(async () => {
  await teardown();
});

it.each([
  ['f', 'CR'],
  ['fo', 'CSQG'],
  ['foo', 'CSQPY'],
  ['foob', 'CSQPYRG'],
  ['fooba', 'CSQPYRK1'],
  ['foobar', 'CSQPYRK1E8']
])('encodes %s without padding', async (input, expected) => {
  const { encoded } = await pg.one(
    `SELECT base32.encode_crockford(convert_to($1, 'UTF8')) AS encoded`,
    [input]
  );
  expect(encoded).toBe(expected);
});

it('uses all 32 Crockford symbols and excludes I, L, O, and U', async () => {
  const { encoded } = await pg.one(
    `SELECT base32.encode_crockford(decode($1, 'hex')) AS encoded`,
    ['00443214c74254b635cf84653a56d7c675be77df']
  );
  expect(encoded).toBe('0123456789ABCDEFGHJKMNPQRSTVWXYZ');
});

it('encodes 80 bits with and without grouping, preserving leading zeroes', async () => {
  const { encoded, grouped } = await pg.one(
    `SELECT base32.encode_crockford(decode($1, 'hex'), false) AS encoded,
            base32.encode_crockford(decode($1, 'hex'), true) AS grouped`,
    ['00010203040506070809']
  );
  expect(encoded).toBe('000G40R40M30E209');
  expect(grouped).toBe('000G-40R4-0M30-E209');
});

it.each([
  ['', ''],
  ['666f', 'CSQG'],
  ['666f6f', 'CSQP-Y'],
  ['ff', 'ZW']
])('groups hex input %s without a trailing separator', async (hex, expected) => {
  const { encoded } = await pg.one(
    `SELECT base32.encode_crockford(decode($1, 'hex'), true) AS encoded`,
    [hex]
  );
  expect(encoded).toBe(expected);
});

it('returns null for a null input or grouping flag', async () => {
  const { null_input, null_grouping } = await pg.one(
    `SELECT base32.encode_crockford(NULL) AS null_input,
            base32.encode_crockford(''::bytea, NULL) AS null_grouping`
  );
  expect(null_input).toBeNull();
  expect(null_grouping).toBeNull();
});
