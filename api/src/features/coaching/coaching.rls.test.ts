import { sql } from 'kysely';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import type { UserTransaction } from '../../db/user-scope.js';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
let clock = Date.parse('2026-12-18T09:00:00Z');
const nextClock = () => new Date(clock++);
const { linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

/** What a coach's transaction with `act_as` reads, updates and inserts, straight against the policies. */
interface Reach {
  workouts: number;
  heads: number;
  updatedWorkouts: number;
  updatedHeads: number;
  insertedWorkout: boolean;
  insertedHead: boolean;
}

/** Seeds one workout and the sync head of `owner` as the database superuser, outside RLS. */
async function seed(owner: string, workoutId: string): Promise<void> {
  await api.postgres.exec(`
    insert into app.workouts (user_id, id, updated_at, seq, started_at)
      values ('${owner}', '${workoutId}', now(), 1, now());
    insert into app.sync_heads (user_id, seq) values ('${owner}', 1) on conflict do nothing;
  `);
}

/** Runs `work` as `authenticated` with the given claims, the way the API's user scope does. */
function asClaims<T>(claims: object, work: (trx: UserTransaction) => Promise<T>): Promise<T> {
  return api.db.transaction().execute(async (trx) => {
    await sql`select set_config('role', 'authenticated', true), set_config('request.jwt.claims', ${JSON.stringify(claims)}, true)`.execute(
      trx,
    );
    return work(trx);
  });
}

async function succeeds(work: () => Promise<unknown>): Promise<boolean> {
  try {
    await work();
    return true;
  } catch {
    return false;
  }
}

const claimsOf = (actor: string, owner: string) => ({
  sub: actor,
  role: 'authenticated',
  act_as: owner,
});

/** Rows of `owner` the actor's transaction sees and updates. */
function readAndUpdate(actor: string, owner: string) {
  return asClaims(claimsOf(actor, owner), async (trx) => {
    const workouts = await trx
      .selectFrom('workouts')
      .select('id')
      .where('user_id', '=', owner)
      .execute();
    const heads = await trx
      .selectFrom('sync_heads')
      .select('seq')
      .where('user_id', '=', owner)
      .execute();
    const updatedWorkouts = await trx
      .updateTable('workouts')
      .set({ completed_at: new Date().toISOString() })
      .where('user_id', '=', owner)
      .executeTakeFirst();
    const updatedHeads = await trx
      .updateTable('sync_heads')
      .set({ seq: 99 })
      .where('user_id', '=', owner)
      .executeTakeFirst();
    return {
      workouts: workouts.length,
      heads: heads.length,
      updatedWorkouts: Number(updatedWorkouts.numUpdatedRows),
      updatedHeads: Number(updatedHeads.numUpdatedRows),
    };
  });
}

/** Whether the actor may insert a workout and a (missing) sync head for `owner`; each in its own transaction. */
async function inserts(actor: string, owner: string) {
  const claims = claimsOf(actor, owner);
  const at = new Date().toISOString();
  const insertedWorkout = await succeeds(() =>
    asClaims(claims, (trx) =>
      trx
        .insertInto('workouts')
        .values({ user_id: owner, id: `by-${actor}`, updated_at: at, seq: 2, started_at: at })
        .execute(),
    ),
  );
  await api.postgres.exec(`delete from app.sync_heads where user_id = '${owner}'`);
  const insertedHead = await succeeds(() =>
    asClaims(claims, (trx) =>
      trx.insertInto('sync_heads').values({ user_id: owner, seq: 5 }).execute(),
    ),
  );
  return { insertedWorkout, insertedHead };
}

async function reachOf(actor: string, owner: string): Promise<Reach> {
  return { ...(await readAndUpdate(actor, owner)), ...(await inserts(actor, owner)) };
}

const NOTHING: Reach = {
  workouts: 0,
  heads: 0,
  updatedWorkouts: 0,
  updatedHeads: 0,
  insertedWorkout: false,
  insertedHead: false,
};

describe('app.row_owner() in the owner policies', () => {
  it('lets an active coach read and write the client’s synced rows and sync head', async () => {
    const { coach, client } = await linkedPair();
    await seed(client, 'rls-active');
    expect(await reachOf(coach, client)).toEqual({
      workouts: 1,
      heads: 1,
      updatedWorkouts: 1,
      updatedHeads: 1,
      insertedWorkout: true,
      insertedHead: true,
    });
  });

  it('gives act_as nothing for a lifter the actor was never linked with', async () => {
    const actor = await api.newUser();
    const stranger = await api.newUser();
    await seed(stranger, 'rls-stranger');
    expect(await reachOf(actor, stranger)).toEqual(NOTHING);
  });

  it('gives act_as nothing once the coaching link has ended', async () => {
    const { coach, client, relationship } = await linkedPair();
    await seed(client, 'rls-ended');
    const ended = await api.call(coach, 'DELETE', `/v1/coach/relationships/${relationship.id}`);
    expect(ended.statusCode).toBe(204);
    expect(await reachOf(coach, client)).toEqual(NOTHING);
  });
});

/** The health tables (GDPR article 9) stay on `auth.uid()`: `act_as` never reaches them. */
const HEALTH_TABLES = ['body_measurements', 'wellness_days', 'wellness_check_ins'] as const;
type HealthTable = (typeof HEALTH_TABLES)[number];

const healthValues = (owner: string, id: string): Record<HealthTable, string> => ({
  body_measurements: `('${owner}', '${id}', now(), 1, '2026-12-17', 'waist', 80)`,
  wellness_days: `('${owner}', '2026-12-${id}', now(), 1, '2026-12-${id}', '{"hrv": 61}')`,
  wellness_check_ins: `('${owner}', '2026-12-${id}', now(), 1, '2026-12-${id}', '{"soreness": 2}')`,
});

const healthColumns: Record<HealthTable, string> = {
  body_measurements: '(user_id, id, updated_at, seq, day, kind, value)',
  wellness_days: '(user_id, id, updated_at, seq, day, document)',
  wellness_check_ins: '(user_id, id, updated_at, seq, day, document)',
};

const insertSql = (table: HealthTable, owner: string, id: string) =>
  `insert into app.${table} ${healthColumns[table]} values ${healthValues(owner, id)[table]}`;

/** What a transaction with `claims` reads, updates and inserts in one health table of `owner`. */
async function healthReach(claims: object, table: HealthTable, owner: string) {
  const read = await asClaims(claims, (trx) =>
    sql<{
      n: number;
    }>`select count(*)::int as n from ${sql.table(`app.${table}`)} where user_id = ${owner}`.execute(
      trx,
    ),
  );
  const updated = await asClaims(claims, (trx) =>
    sql`update ${sql.table(`app.${table}`)} set seq = seq + 1 where user_id = ${owner}`.execute(
      trx,
    ),
  );
  const inserted = await succeeds(() =>
    asClaims(claims, (trx) => sql.raw(insertSql(table, owner, '16')).execute(trx)),
  );
  return {
    read: read.rows[0]?.n ?? 0,
    updated: Number(updated.numAffectedRows ?? 0),
    inserted,
  };
}

describe('health tables in the owner policies', () => {
  it.each(HEALTH_TABLES)(
    'keeps %s from an active coach acting for the client, and open to the client',
    async (table) => {
      const { coach, client } = await linkedPair();
      await api.postgres.exec(insertSql(table, client, '17'));
      expect(await healthReach(claimsOf(coach, client), table, client)).toEqual({
        read: 0,
        updated: 0,
        inserted: false,
      });
      const own = { sub: client, role: 'authenticated' };
      expect(await healthReach(own, table, client)).toEqual({
        read: 1,
        updated: 1,
        inserted: true,
      });
    },
  );
});
