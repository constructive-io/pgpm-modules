-- Deploy schemas/app_jobs/procedures/grants/grant_execute_add_scheduled_job_to_platform_service to pg

-- requires: schemas/app_jobs/schema
-- requires: schemas/app_jobs/procedures/add_scheduled_job

BEGIN;

-- The queue primitive takes any task and payload, so no request role holds it:
-- on the pg-wire lane that would let tenant SQL queue platform work. Request
-- roles queue work by writing a row whose SECURITY DEFINER trigger enqueues it,
-- or through a task-specific SECURITY DEFINER enqueue that fixes the task and
-- builds the payload from its subject. The platform login enqueues
-- directly (worker, reconciler, gateway), on a claimed transaction.
REVOKE EXECUTE ON FUNCTION app_jobs.add_scheduled_job(text, json, json, text, text, integer, integer, uuid, uuid, text, uuid, uuid, uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION app_jobs.add_scheduled_job(text, json, json, text, text, integer, integer, uuid, uuid, text, uuid, uuid, uuid) TO platform_service;

COMMIT;
