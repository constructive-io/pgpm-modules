# PGPM Modules Verification Checklist

## What This Checklist Means

✅ **When a module is checked, it means:**

1. **Complete File Structure**: Every file in `deploy/**/*.sql` has a corresponding file in both `revert/**/*.sql` and `verify/**/*.sql`
2. **Functional Verification**: All deploy, revert, and verify operations work properly
3. **Proper Verification Utilities**: The verify scripts use the `pgpm-verify` package's utilities from `packages/utils/verify`
4. **Dependency Requirements**: If verification utilities are used, `pgpm-verify` is properly declared as a dependency in the project's control file

## Verification Requirements

- **Deploy**: Contains the actual SQL changes/additions
- **Revert**: Contains SQL to undo the deploy changes
- **Verify**: Contains SQL to verify the changes were applied correctly (should use `pgpm-verify` utilities)
- **Control File**: Must include `pgpm-verify` as a dependency if verification utilities are used

---

## Data Types

### Core Types
- [ ] `packages/data-types/types` - Core data types
- [ ] `packages/data-types/uuid` - UUID utilities
- [ ] `packages/data-types/stamps` - Timestamp utilities
- [ ] `packages/data-types/geotypes` - Geographic data types

## Jobs & Background Processing

### Job Management
- [ ] `packages/jobs/database-jobs` - Database-specific job handling

## Meta & Database Introspection

### Database Metadata
- [ ] `packages/metaschema-schema` - Database metadata schema and utilities
- [ ] `packages/metaschema-modules` - Module metadata handling

## Scope & Resolution

### Scope-Chain Resolution
- [ ] `packages/app-scope` - Portable scope-chain resolution primitive (ordered scope frames + platform database lookup)
- [ ] `packages/function-resolution` - Cross-scope function-definition resolution and resolver-aware enqueue

## Security & Authentication

### Core Security
- [ ] `packages/supabase` - Supabase PostgREST role and identity claim bridge
- [ ] `packages/security/defaults` - Security defaults
- [ ] `packages/security/jwt-claims` - JWT claim handling
- [ ] `packages/security/totp` - Time-based One-Time Password (TOTP)

### Encryption & Secrets

## Utilities

### Core Utilities
- [ ] `packages/utils/utils` - General utility functions
- [ ] `packages/utils/verify` - Verification utilities (used by other modules)
- [ ] `packages/utils/inflection` - String inflection utilities
- [ ] `packages/utils/base32` - Base32 encoding/decoding
- [ ] `packages/utils/faker` - Fake data generation
- [ ] `packages/db-utils` - General database utilities (deep jsonb merge/set, timestamps, column smart comments)
- [ ] `packages/infra-utils` - Typed parameter interface for infrastructure resource bundles (declared params, bindings, k8s quantities, admission)

## Metrics & Analytics

### Performance & Tracking
- [ ] `packages/metrics/measurements` - Measurement utilities

## Reference Data

### Geographic Reference
- [x] `packages/us-states` - US states, District of Columbia, and inhabited territories (FIPS + ISO 3166-2)
- [x] `packages/countries` - ISO 3166-1 countries (alpha-2/alpha-3, E.164 dial codes, ISO 4217 currencies, flag slugs) and ISO 3166-2 subdivisions

