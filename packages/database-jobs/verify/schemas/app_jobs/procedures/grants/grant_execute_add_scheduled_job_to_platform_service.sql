-- Verify schemas/app_jobs/procedures/grants/grant_execute_add_scheduled_job_to_platform_service on pg

BEGIN;

SELECT assert_function_grant('app_jobs.add_scheduled_job(text, json, json, text, text, integer, integer, uuid, uuid, text, uuid, uuid, uuid)'::regprocedure, 'platform_service', 'EXECUTE');
SELECT 1 / (NOT has_function_privilege('authenticated', 'app_jobs.add_scheduled_job(text, json, json, text, text, integer, integer, uuid, uuid, text, uuid, uuid, uuid)'::regprocedure, 'EXECUTE'))::int;

ROLLBACK;
