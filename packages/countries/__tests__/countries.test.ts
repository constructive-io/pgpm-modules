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

describe('countries', () => {
  it('seeds all 252 countries aligned with @constructive-io/country-flags', async () => {
    const r = await pg.query(`SELECT count(*)::int AS total FROM countries.countries`);
    expect(r.rows[0].total).toBe(252);
  });

  it('stores ISO alpha-2/alpha-3, E.164 dial code, currency, and flag slug', async () => {
    const r = await pg.query(
      `SELECT code, alpha3, name, dial_code, currency_code, flag_slug, flag_svg, subdivision_label
       FROM countries.countries
       WHERE code IN ('US', 'CA', 'GB', 'JP', 'DE')
       ORDER BY code`
    );
    expect(r.rows).toEqual([
      {
        code: 'CA',
        alpha3: 'CAN',
        name: 'Canada',
        dial_code: '+1',
        currency_code: 'CAD',
        flag_slug: 'ca',
        flag_svg: '3x2/CA.svg',
        subdivision_label: 'Province'
      },
      {
        code: 'DE',
        alpha3: 'DEU',
        name: 'Germany',
        dial_code: '+49',
        currency_code: 'EUR',
        flag_slug: 'de',
        flag_svg: '3x2/DE.svg',
        subdivision_label: 'State'
      },
      {
        code: 'GB',
        alpha3: 'GBR',
        name: 'United Kingdom',
        dial_code: '+44',
        currency_code: 'GBP',
        flag_slug: 'gb',
        flag_svg: '3x2/GB.svg',
        subdivision_label: 'Country / Region'
      },
      {
        code: 'JP',
        alpha3: 'JPN',
        name: 'Japan',
        dial_code: '+81',
        currency_code: 'JPY',
        flag_slug: 'jp',
        flag_svg: '3x2/JP.svg',
        subdivision_label: 'Prefecture'
      },
      {
        code: 'US',
        alpha3: 'USA',
        name: 'United States',
        dial_code: '+1',
        currency_code: 'USD',
        flag_slug: 'us',
        flag_svg: '3x2/US.svg',
        subdivision_label: 'State'
      }
    ]);
  });

  it('supports dial code lookups', async () => {
    const r = await pg.query(
      `SELECT code FROM countries.countries WHERE dial_code = '+1' ORDER BY code`
    );
    const codes = r.rows.map((row: { code: string }) => row.code);
    expect(codes).toContain('US');
    expect(codes).toContain('CA');
    expect(codes).toContain('PR');
  });

  it('seeds ISO 3166-2 subdivisions keyed by country_code', async () => {
    const total = await pg.query(
      `SELECT count(*)::int AS total, count(DISTINCT country_code)::int AS countries
       FROM countries.subdivisions`
    );
    expect(total.rows[0]).toEqual({ total: 329, countries: 14 });

    const us = await pg.query(
      `SELECT count(*)::int AS n FROM countries.subdivisions WHERE country_code = 'US'`
    );
    expect(us.rows[0].n).toBe(56);

    const ca = await pg.query(
      `SELECT code, iso_code, name FROM countries.subdivisions
       WHERE country_code = 'CA' AND code = 'ON'`
    );
    expect(ca.rows[0]).toEqual({
      code: 'ON',
      iso_code: 'CA-ON',
      name: 'Ontario'
    });
  });

  it('enforces foreign key integrity between subdivisions and countries', async () => {
    await pg.expectError(
      () =>
        pg.query(
          `INSERT INTO countries.subdivisions (country_code, code, iso_code, name)
           VALUES ('ZZ', '01', 'ZZ-01', 'Invalid')`
        ),
      /foreign key constraint/
    );
  });
});
