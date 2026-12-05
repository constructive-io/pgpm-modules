-- Verify schemas/app_jobs/procedures/grants/grant_execute_add_job_to_platform_service on pg

BEGIN;

SELECT assert_function_grant('app_jobs.add_job(text, json, text, text, timestamptz, integer, integer, uuid, uuid, text, uuid, text, uuid, uuid, uuid)'::regprocedure, 'platform_service', 'EXECUTE');
SELECT 1 / (NOT has_function_privilege('authenticated', 'app_jobs.add_job(text, json, text, text, timestamptz, integer, integer, uuid, uuid, text, uuid, text, uuid, uuid, uuid)'::regprocedure, 'EXECUTE'))::int;

ROLLBACK;
