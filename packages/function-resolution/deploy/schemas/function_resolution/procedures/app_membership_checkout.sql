-- Deploy schemas/function_resolution/procedures/app_membership_checkout to pg

-- requires: schemas/function_resolution/schema
-- requires: metaschema-modules:schemas/metaschema_modules_public/tables/memberships_module/table
-- requires: metaschema-schema:schemas/metaschema_public/tables/schema/table
-- requires: pgpm-jwt-claims:schemas/jwt_private/procedures/require_database_id
-- requires: errors:schemas/errors/procedures/raise_error

BEGIN;

CREATE FUNCTION function_resolution.app_membership_checkout()
RETURNS TABLE (
    private_schema text,
    active_app_membership_function text,
    app_membership_auto_approves_function text
) AS $$
BEGIN
    RETURN QUERY
    SELECT s.schema_name, m.active_app_membership_function, m.app_membership_auto_approves_function
    FROM metaschema_modules_public.memberships_module AS m
    JOIN metaschema_public.schema AS s ON s.id OPERATOR(pg_catalog.=) m.private_schema_id
    WHERE m.database_id OPERATOR(pg_catalog.=) jwt_private.require_database_id()
      AND m.scope OPERATOR(pg_catalog.=) 'app'
      AND m.active_app_membership_function IS NOT NULL
      AND m.app_membership_auto_approves_function IS NOT NULL;

    IF NOT FOUND THEN
        PERFORM errors.raise_error(
            'APP_MEMBERSHIPS_MODULE_REQUIRED',
            pg_catalog.jsonb_build_object('required_module', 'memberships_module', 'required_scope', 'app', 'requested_by', 'billing'),
            'internal'
        );
    END IF;
END;
$$ LANGUAGE plpgsql STABLE SECURITY DEFINER;

REVOKE ALL ON FUNCTION function_resolution.app_membership_checkout() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION function_resolution.app_membership_checkout() TO authenticated;

COMMIT;
