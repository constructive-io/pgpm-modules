-- Verify schemas/metaschema_modules_public/tables/principals_module/table on pg

BEGIN;

SELECT id, database_id, schema_id, private_schema_id, principals_table_id,
       principal_entities_table_id, principal_scope_overrides_table_id,
       users_table_id, principals_table_name,
       create_principal_function, delete_principal_function,
       create_org_principal_function, delete_org_principal_function,
       sweep_expired_principals_function
  FROM metaschema_modules_public.principals_module
 WHERE FALSE;

ROLLBACK;
