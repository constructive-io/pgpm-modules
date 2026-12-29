# @pgpm/countries

PostgreSQL reference module for ISO 3166-1 countries and ISO 3166-2 subdivisions, aligned with `@constructive-io/country-flags`.

## Schema

- `countries.countries` (252 rows):
  - `code` (`char(2)`, PK): ISO 3166-1 alpha-2 uppercase country code (`US`, `CA`, `GB`, `JP`, ...)
  - `alpha3` (`char(3)`, UNIQUE, nullable): ISO 3166-1 alpha-3 uppercase code (`USA`, `CAN`, `GBR`, `JPN`, ...)
  - `name` (`text`, UNIQUE): English display name matching `@constructive-io/country-flags`
  - `dial_code` (`text`, indexed, nullable): E.164 international dialing code (`+1`, `+44`, `+81`, ...)
  - `currency_code` (`char(3)`, indexed, nullable): ISO 4217 currency code (`USD`, `CAD`, `GBP`, `JPY`, ...)
  - `flag_slug` (`text`, UNIQUE): Lowercase semantic flag slug matching `@constructive-io/country-flags` (`us`, `ca`, `gb`, ...)
  - `flag_svg` (`text`, UNIQUE): Relative 3:2 SVG path inside `@constructive-io/country-flags` (`3x2/US.svg`)
  - `subdivision_label` (`text`, nullable): Localized administrative label (`State`, `Province`, `Prefecture`, `Canton`, ...)
- `countries.subdivisions` (329 rows across 14 countries):
  - `country_code` (`char(2)`, FK → `countries.countries(code)` ON DELETE CASCADE)
  - `code` (`text`): ISO 3166-2 subdivision code without country prefix (`CA`, `ON`, `NSW`, `13`, ...)
  - `iso_code` (`text`, UNIQUE): Full ISO 3166-2 code (`US-CA`, `CA-ON`, `AU-NSW`, `JP-13`, ...)
  - `name` (`text`, indexed): Display name
  - Composite PK: `(country_code, code)`

## Usage

```bash
pgpm deploy --database your_db --createdb --yes
```
