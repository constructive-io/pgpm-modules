import { getConnections, PgTestClient } from 'pgsql-test';

let pg: PgTestClient;
let teardown: () => Promise<void>;

beforeAll(async () => {
  ({ pg, teardown } = await getConnections());
});

afterAll(async () => {
  await teardown();
});

beforeEach(async () => {
  await pg.beforeEach();
});

afterEach(async () => {
  await pg.afterEach();
});

describe('us_states.states', () => {
  it('seeds 56 rows — 50 states + DC + 5 inhabited territories', async () => {
    const r = await pg.query(`SELECT count(*)::int AS total FROM us_states.states`);
    expect(r.rows[0].total).toBe(56);
  });

  it('seeds 50 states, 1 federal district, and 5 territories', async () => {
    const states = await pg.query(
      `SELECT count(*)::int AS n FROM us_states.states WHERE is_state = true`
    );
    const territories = await pg.query(
      `SELECT count(*)::int AS n FROM us_states.states WHERE is_territory = true`
    );
    const dc = await pg.query(
      `SELECT code, name, fips, iso_code, is_state, is_territory, admitted_on
       FROM us_states.states WHERE code = 'DC'`
    );

    expect(states.rows[0].n).toBe(50);
    expect(territories.rows[0].n).toBe(5);
    expect(dc.rows[0]).toEqual({
      code: 'DC',
      name: 'District of Columbia',
      fips: '11',
      iso_code: 'US-DC',
      is_state: false,
      is_territory: false,
      admitted_on: null
    });
  });

  it('looks up states by code, FIPS, and ISO 3166-2 code', async () => {
    const r = await pg.query(
      `SELECT code, name, capital, region, fips, iso_code
       FROM us_states.states WHERE code = 'CA'`
    );
    expect(r.rows[0]).toEqual({
      code: 'CA',
      name: 'California',
      capital: 'Sacramento',
      region: 'West',
      fips: '06',
      iso_code: 'US-CA'
    });
  });

  it('includes all 5 inhabited territories with FIPS and ISO codes', async () => {
    const r = await pg.query(
      `SELECT code, iso_code, fips FROM us_states.states
       WHERE is_territory = true ORDER BY code`
    );
    expect(r.rows).toEqual([
      { code: 'AS', iso_code: 'US-AS', fips: '60' },
      { code: 'GU', iso_code: 'US-GU', fips: '66' },
      { code: 'MP', iso_code: 'US-MP', fips: '69' },
      { code: 'PR', iso_code: 'US-PR', fips: '72' },
      { code: 'VI', iso_code: 'US-VI', fips: '78' }
    ]);
  });

  it('distributes rows across 4 census regions plus Territories', async () => {
    const r = await pg.query(
      `SELECT region, count(*)::int AS n
       FROM us_states.states GROUP BY region ORDER BY region`
    );
    const byRegion = Object.fromEntries(
      r.rows.map((row: { region: string; n: number }) => [row.region, row.n])
    );
    expect(Object.keys(byRegion).sort()).toEqual([
      'Midwest',
      'Northeast',
      'South',
      'Territories',
      'West'
    ]);
    const total = Object.values(byRegion).reduce(
      (acc: number, n) => acc + (n as number),
      0
    );
    expect(total).toBe(56);
  });
});
