-- Deploy schemas/metaschema_modules_public/tables/principals_module/table to pg

-- requires: schemas/metaschema_modules_public/schema

BEGIN;

CREATE TABLE metaschema_modules_public.principals_module (
    id uuid PRIMARY KEY DEFAULT uuidv7(),
    database_id uuid NOT NULL,

    schema_id uuid NOT NULL DEFAULT uuid_nil(),
    private_schema_id uuid NOT NULL DEFAULT uuid_nil(),
    principals_table_id uuid NOT NULL DEFAULT uuid_nil(),
    principal_entities_table_id uuid NOT NULL DEFAULT uuid_nil(),
    principal_scope_overrides_table_id uuid NOT NULL DEFAULT uuid_nil(),
    users_table_id uuid NOT NULL DEFAULT uuid_nil(),

    principals_table_name text NOT NULL DEFAULT 'principals',
    create_principal_function text NOT NULL DEFAULT 'create_principal',
    delete_principal_function text NOT NULL DEFAULT 'delete_principal',

    -- Org principal function names (only generated when org memberships exist)
    create_org_principal_function text NOT NULL DEFAULT 'create_org_principal',
    delete_org_principal_function text NOT NULL DEFAULT 'delete_org_principal',

    -- principals:expire_sweep target: retires principals past expires_at
    sweep_expired_principals_function text NOT NULL DEFAULT 'sweep_expired_principals',

    CONSTRAINT db_fkey FOREIGN KEY (database_id) REFERENCES metaschema_public.database (id) ON DELETE CASCADE,
    CONSTRAINT schema_fkey FOREIGN KEY (schema_id) REFERENCES metaschema_public.schema (id) ON DELETE CASCADE,
    CONSTRAINT private_schema_fkey FOREIGN KEY (private_schema_id) REFERENCES metaschema_public.schema (id) ON DELETE CASCADE,
    CONSTRAINT principals_table_fkey FOREIGN KEY (principals_table_id) REFERENCES metaschema_public.table (id) ON DELETE CASCADE,
    CONSTRAINT principal_entities_table_fkey FOREIGN KEY (principal_entities_table_id) REFERENCES metaschema_public.table (id) ON DELETE CASCADE,
    CONSTRAINT principal_scope_overrides_table_fkey FOREIGN KEY (principal_scope_overrides_table_id) REFERENCES metaschema_public.table (id) ON DELETE CASCADE,
    CONSTRAINT users_table_fkey FOREIGN KEY (users_table_id) REFERENCES metaschema_public.table (id) ON DELETE CASCADE,
    CONSTRAINT principals_module_database_id_key UNIQUE (database_id)
);

CREATE INDEX principals_module_principal_entities_table_id_idx ON metaschema_modules_public.principals_module ( principal_entities_table_id );
CREATE INDEX principals_module_principal_scope_overrides_table_id_idx ON metaschema_modules_public.principals_module ( principal_scope_overrides_table_id );
CREATE INDEX principals_module_principals_table_id_idx ON metaschema_modules_public.principals_module ( principals_table_id );
CREATE INDEX principals_module_users_table_id_idx ON metaschema_modules_public.principals_module ( users_table_id );
CREATE INDEX principals_module_schema_id_idx ON metaschema_modules_public.principals_module ( schema_id );
CREATE INDEX principals_module_private_schema_id_idx ON metaschema_modules_public.principals_module ( private_schema_id );

COMMENT ON CONSTRAINT principals_table_fkey
     ON metaschema_modules_public.principals_module IS E'@behavior -*';
COMMENT ON CONSTRAINT users_table_fkey
     ON metaschema_modules_public.principals_module IS E'@behavior -*';
COMMENT ON CONSTRAINT principal_entities_table_fkey
     ON metaschema_modules_public.principals_module IS E'@behavior -*';
COMMENT ON CONSTRAINT principal_scope_overrides_table_fkey
     ON metaschema_modules_public.principals_module IS E'@behavior -*';

COMMENT ON TABLE metaschema_modules_public.principals_module IS 'Provisions principals as authorization data, with no dependency on sessions or sign-in: the principals, principal_entities and principal_scope_overrides tables, the create/update/delete and scope mutations, the permission lookup tables that keep a principal''s permissions in step with its owner''s, and the expiry sweep. The caller that opens the transaction sets jwt.claims.principal_id to a principal''s user_id. Credentials for principals (API keys, child sessions, token exchange) are principal_auth_module, which builds on this one.';

-- Tables this module generates, as opposed to tables it is handed (an
-- entity or users table it points at): the @module_table marker is what
-- metaschema_modules_private.tg_module_install_provenance attributes to this
-- install, keyed by the role name in the column.
COMMENT ON COLUMN metaschema_modules_public.principals_module.principal_entities_table_id IS '@module_table';
COMMENT ON COLUMN metaschema_modules_public.principals_module.principal_scope_overrides_table_id IS '@module_table';
COMMENT ON COLUMN metaschema_modules_public.principals_module.principals_table_id IS '@module_table';

COMMIT;
