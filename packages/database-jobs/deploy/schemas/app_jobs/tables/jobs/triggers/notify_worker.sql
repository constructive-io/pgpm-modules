-- Deploy schemas/app_jobs/tables/jobs/triggers/notify_worker to pg
-- requires: schemas/app_jobs/schema
-- requires: schemas/app_jobs/tables/jobs/table
-- requires: schemas/app_jobs/procedures/do_notify
-- requires: schemas/app_jobs/tables/jobs/triggers/increase_job_queue_count

BEGIN;
CREATE FUNCTION app_jobs.tg_jobs__after_insert ()
  RETURNS TRIGGER
  AS $$
BEGIN
  PERFORM
    pg_notify('jobs:insert', '');
  PERFORM pg_notify('jobs:insert', ceil(extract(epoch FROM run_at - clock_timestamp()) * 1000)::bigint::text)
    FROM inserted_jobs
    WHERE task_identifier = 'storage:confirm_upload' AND run_at > now();
  RETURN NULL;
END;
$$
LANGUAGE plpgsql;

CREATE TRIGGER _900_after_insert
  AFTER INSERT ON app_jobs.jobs
  REFERENCING NEW TABLE AS inserted_jobs
  FOR EACH STATEMENT
  EXECUTE PROCEDURE app_jobs.tg_jobs__after_insert ();
COMMIT;
