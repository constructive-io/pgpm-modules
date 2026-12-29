# @pgpm/us-states

PostgreSQL reference module for the 50 U.S. states, District of Columbia, and 5 inhabited U.S. territories (56 rows total).

## Schema

- `us_states.states`:
  - `code` (`char(2)`, PK): USPS / ISO 3166-2:US 2-letter code (`AL`, `CA`, `DC`, `PR`, ...)
  - `name` (`text`, UNIQUE): Official name
  - `capital` (`text`): Capital city
  - `region` (`text`, indexed): U.S. Census region (`Northeast`, `Midwest`, `South`, `West`, or `Territories`)
  - `fips` (`char(2)`, UNIQUE): 2-digit FIPS state/territory code
  - `iso_code` (`text`, UNIQUE): Full ISO 3166-2 code (`US-CA`, `US-DC`, `US-PR`, ...)
  - `is_state` (`boolean`): `true` for the 50 states, `false` for DC and territories
  - `is_territory` (`boolean`): `true` for the 5 inhabited territories (`AS`, `GU`, `MP`, `PR`, `VI`)
  - `admitted_on` (`date`, nullable): Date admitted to the Union (`NULL` for DC and territories)

## Usage

```bash
pgpm deploy --database your_db --createdb --yes
```
