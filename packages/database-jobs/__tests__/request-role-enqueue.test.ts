import { getConnections, PgTestClient } from 'pgsql-test';

/**
 * No request role may queue an arbitrary task (constructive-planning#2367).
 *
 * On the pg-wire lane (E3) tenant function code and API keys connect through
 * the proxy, whose login holds `authenticated_client` and so `authenticated`.
 * `add_job` takes any task identifier and payload, so a request-role grant on
 * it let lane SQL queue platform work (`deployment:function_deprovision`,
 * `email:send`, ...). Request roles queue work by writing a row whose
 * SECURITY DEFINER trigger enqueues its own task, or through a task-specific
 * SECURITY DEFINER enqueue that fixes the task and builds its payload.
 */

let pg: PgTestClient;
let db: PgTestClient;
let teardown: () => Promise<void>;

const database_id = '5b720132-17d5-424d-9bcb-ee7b17c13d43';
const actor_id = 'b9d22af1-62c7-43a5-b8c4-50630bbd4962';

const claims = {
  'jwt.claims.database_id': database_id,
  'jwt.claims.user_id': actor_id,
  'jwt.claims.principal_id': actor_id
};

const deprovision = `SELECT app_jobs.add_job(
  'deployment:function_deprovision',
  json_build_object('service_name', 'victim-svc', 'database_id', gen_random_uuid())
)`;

beforeAll(async () => {
  ({ pg, db, teardown } = await getConnections());
}, 120_000);

afterAll(async () => {
  await teardown();
});

beforeEach(async () => {
  await pg.beforeEach();
  await db.beforeEach();
});

afterEach(async () => {
  await db.afterEach();
  await pg.afterEach();
});

describe('a request role cannot queue an arbitrary task', () => {
  it('refuses add_job to authenticated', async () => {
    db.setContext({ role: 'authenticated', ...claims });
    await db.expectError(() => db.query(deprovision), /permission denied for function add_job/);
  });

  it('refuses add_scheduled_job to authenticated', async () => {
    db.setContext({ role: 'authenticated', ...claims });
    await db.expectError(
      () =>
        db.query(`SELECT app_jobs.add_scheduled_job(
          'registry:revoke_binding', '{}'::json, json_build_object('rule', '0 * * * * *')
        )`),
      /permission denied for function add_scheduled_job/
    );
  });

  it('refuses add_job to authenticated_client', async () => {
    pg.setContext({ role: 'authenticated_client', ...claims });
    await pg.expectError(() => pg.query(deprovision), /permission denied for function add_job/);
  });

  it('lets the platform login enqueue directly', async () => {
    const { rows } = await pg.query(
      `SELECT has_function_privilege('platform_service', p.oid, 'EXECUTE') AS platform,
              has_function_privilege('authenticated', p.oid, 'EXECUTE') AS authenticated
         FROM pg_proc p
        WHERE p.oid IN ('app_jobs.add_job'::regproc, 'app_jobs.add_scheduled_job'::regproc)`
    );
    expect(rows).toEqual([
      { platform: true, authenticated: false },
      { platform: true, authenticated: false }
    ]);
  });
});
