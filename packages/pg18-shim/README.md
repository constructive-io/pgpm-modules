# @pgpm/pg18-shim

Opt-in UUIDv7 support for PostgreSQL servers without the built-in `uuidv7()`.
Declare `pgpm-pg18-shim` explicitly and deploy it before modules that use
`uuidv7()` in column defaults.

On PostgreSQL 18, the package leaves the native function untouched. On older
servers without a UUIDv7 generator, it creates `public.uuidv7()` with a Unix
millisecond timestamp and RFC 9562 version, variant, and random bits. It does
not implement PostgreSQL 18's optional time-shift argument or guarantee order
within a millisecond. The package does not replace an existing
`public.uuidv7()` and only reverts its own function.
