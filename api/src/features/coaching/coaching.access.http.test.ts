import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient, type Method, type Profile } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
let clock = Date.parse('2026-12-18T09:00:00Z');
const nextClock = () => new Date(clock++);
const { as, profileOf, linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

describe('coach acting for a client', () => {
  it('lets an active coach read and write the client’s training data, and keeps others out', async () => {
    const { coach, client } = await linkedPair();
    const other = await api.newUser();
    await api.call(client, 'POST', '/v1/sync/push', {
      rows: {
        workouts: [
          {
            id: 'w-client',
            updated_at: '2026-12-18T09:00:00.000000Z',
            data: { started_at: '2026-12-18T09:00:00.000000Z' },
          },
        ],
      },
    });
    const seen = await as(coach, 'GET', '/v1/workouts', undefined, client);
    expect(seen.statusCode, seen.body).toBe(200);
    expect((seen.json() as { workouts: { id: string }[] }).workouts.map((w) => w.id)).toEqual([
      'w-client',
    ]);
    expect(
      ((await api.call(coach, 'GET', '/v1/workouts')).json() as { workouts: unknown[] }).workouts,
    ).toEqual([]);
    const stranger = await as(other, 'GET', '/v1/workouts', undefined, client);
    expect(stranger.statusCode).toBe(403);
    expect(stranger.json()).toMatchObject({ code: 'not_your_client' });
    const invalid = await as(coach, 'GET', '/v1/workouts', undefined, 'nope');
    expect(invalid.statusCode).toBe(400);
    expect((await as(coach, 'DELETE', '/v1/account', undefined, client)).json()).toMatchObject({
      code: 'client_scope_not_allowed',
    });
    expect((await as(coach, 'GET', '/v1/wellness/days', undefined, client)).statusCode).toBe(400);
    const cardio = '/v1/cardio/settings';
    expect((await as(coach, 'GET', cardio, undefined, client)).statusCode).toBe(200);
    expect((await as(coach, 'PATCH', cardio, { weekly_minutes: 60 }, client)).json()).toMatchObject(
      {
        code: 'client_scope_not_allowed',
      },
    );

    const program = {
      id: 'coach-program',
      name: 'Coach Block',
      days: [
        {
          id: 'd1',
          name: 'Upper',
          slots: [{ id: 'd1.1', exercise: 'lib.bench-press', sets: [{ x: 3, reps: '8', rir: 2 }] }],
        },
      ],
    };
    const made = await as(coach, 'POST', '/v1/programs', { document: program }, client);
    expect(made.statusCode, made.body).toBe(201);
    const forClient = await api.call(client, 'GET', '/v1/programs');
    expect((forClient.json() as { programs: { id: string }[] }).programs.map((p) => p.id)).toEqual([
      'coach-program',
    ]);
    expect(
      ((await api.call(coach, 'GET', '/v1/programs')).json() as { programs: unknown[] }).programs,
    ).toEqual([]);

    const session = await as(
      coach,
      'PUT',
      '/v1/planned-sessions/coach-day',
      {
        day: '2026-12-21',
        kind: 'strength',
        document: { title: 'Upper A', strength: { source: 'routine', routineId: 'r1' } },
      },
      client,
    );
    expect(session.statusCode, session.body).toBe(201);
    const calendar = await api.call(client, 'GET', '/v1/planned-sessions?day=2026-12-21');
    expect(
      (calendar.json() as { sessions: { id: string; title?: string }[] }).sessions[0],
    ).toMatchObject({
      id: 'coach-day',
      document: { title: 'Upper A' },
    });
    const clientOwnPlan = await api.call(client, 'PUT', '/v1/planned-sessions/own', {
      day: '2026-12-22',
      kind: 'rest',
    });
    expect(clientOwnPlan.statusCode).toBe(403);
    expect(clientOwnPlan.json()).toMatchObject({ code: 'managed_by_coach' });
    expect((await api.call(client, 'DELETE', '/v1/programs/coach-program')).statusCode).toBe(403);
  });

  it('keeps health, settings writes, sync, backup, API keys and account closed to a coach', async () => {
    const { coach, client } = await linkedPair();
    const closed: [Method, string][] = [
      ['GET', '/v1/wellness/days'],
      ['GET', '/v1/body-measurements'],
      ['POST', '/v1/body-measurements'],
      ['DELETE', '/v1/body-measurements/m1'],
      ['PATCH', '/v1/settings'],
      ['GET', '/v1/sync/pull'],
      ['POST', '/v1/sync/push'],
      ['GET', '/v1/sync/overview'],
      ['GET', '/v1/backup'],
      ['POST', '/v1/backup'],
      ['GET', '/v1/api-keys'],
      ['POST', '/v1/api-keys'],
      ['DELETE', '/v1/api-keys/k1'],
      ['DELETE', '/v1/account'],
      ['POST', '/v1/history-import'],
      ['GET', '/v1/csv-export/workouts'],
      ['DELETE', '/v1/training-history'],
      ['DELETE', '/v1/wellness-data'],
    ];
    for (const [method, url] of closed) {
      const response = await as(coach, method, url, method === 'GET' ? undefined : {}, client);
      expect(response.statusCode, `${method} ${url}`).toBe(400);
      expect(response.json(), `${method} ${url}`).toMatchObject({
        code: 'client_scope_not_allowed',
      });
    }
    expect((await as(coach, 'GET', '/v1/settings', undefined, client)).statusCode).toBe(200);
    // Where the client trains, too: a coach reads it and the client sets it.
    expect((await as(coach, 'GET', '/v1/gyms/active', undefined, client)).statusCode).toBe(200);
    for (const [method, url] of [
      ['POST', '/v1/gyms'],
      ['PATCH', '/v1/gyms/g1'],
      ['DELETE', '/v1/gyms/g1'],
      ['PUT', '/v1/gyms/active'],
    ] as [Method, string][])
      expect((await as(coach, method, url, {}, client)).statusCode, `${method} ${url}`).toBe(400);
    // Coach routes always act for the signed-in lifter, whatever the header says.
    const own = await as(coach, 'GET', '/v1/coach/profile', undefined, client);
    expect((own.json() as Profile).user_id).toBe(coach);
  });

  it('refuses every plan write of a managed client but still takes logged workouts', async () => {
    const { client } = await linkedPair();
    const refused: [Method, string, unknown][] = [
      ['POST', '/v1/programs', { document: {} }],
      ['POST', '/v1/routines', {}],
      ['PATCH', '/v1/routines/r1', {}],
      ['POST', '/v1/routine-folders', {}],
      ['DELETE', '/v1/routine-folders/f1', undefined],
      ['PUT', '/v1/planned-sessions/p1', { day: '2026-12-22', kind: 'rest' }],
      ['POST', '/v1/backup', {}],
    ];
    for (const [method, url, body] of refused) {
      const response = await api.call(client, method, url, body);
      expect(response.statusCode, `${method} ${url}`).toBe(403);
      expect(response.json(), `${method} ${url}`).toMatchObject({ code: 'managed_by_coach' });
    }
    expect((await api.call(client, 'GET', '/v1/programs')).statusCode).toBe(200);
    const logged = await api.call(client, 'POST', '/v1/workouts', {
      started_at: '2026-12-18T09:00:00.000000Z',
    });
    expect(logged.statusCode, logged.body).toBe(201);
  });

  it('rejects plan rows a managed client pushes by sync but still takes workouts', async () => {
    const { client } = await linkedPair();
    const at = '2026-12-18T10:00:00.000000Z';
    const phone = device(api, client);
    const answer = await phone.push({
      planned_sessions: [
        {
          id: 'mine',
          updated_at: at,
          data: {
            day: '2026-12-21',
            kind: 'rest',
            sort_order: 0,
            document: {},
            created_at: at,
            edited_at: at,
          },
        },
      ],
      workouts: [{ id: 'w-logged', updated_at: at, data: { started_at: at } }],
    });
    expect(answer.applied).toBe(1);
    expect(answer.rejected).toEqual([
      expect.objectContaining({
        collection: 'planned_sessions',
        id: 'mine',
        reason: 'managed_read_only',
        current: expect.objectContaining({ deleted: true }),
      }),
    ]);
    const page = await device(api, client).pullAll();
    expect(page.workouts?.map((row) => row.id)).toEqual(['w-logged']);
    expect(page.planned_sessions).toBeUndefined();
  });

  it('lets a coach work through an API key, with the key’s scope still enforced', async () => {
    const { coach, client } = await linkedPair();
    const readKey = (
      await api.call(coach, 'POST', '/v1/api-keys', { name: 'read', scopes: ['read'] })
    ).json() as { key: string };
    const writeKey = (
      await api.call(coach, 'POST', '/v1/api-keys', { name: 'write', scopes: ['write'] })
    ).json() as { key: string };
    const read = await api.app.inject({
      method: 'GET',
      url: '/v1/workouts',
      headers: { authorization: `Bearer ${readKey.key}`, 'x-soretoday-client': client },
    });
    expect(read.statusCode, read.body).toBe(200);
    const refused = await api.app.inject({
      method: 'PUT',
      url: '/v1/planned-sessions/via-key',
      headers: { authorization: `Bearer ${readKey.key}`, 'x-soretoday-client': client },
      payload: { day: '2026-12-21', kind: 'rest' },
    });
    expect(refused.statusCode).toBe(403);
    expect(refused.json()).toMatchObject({ code: 'insufficient_scope' });
    const written = await api.app.inject({
      method: 'PUT',
      url: '/v1/planned-sessions/via-key',
      headers: { authorization: `Bearer ${writeKey.key}`, 'x-soretoday-client': client },
      payload: { day: '2026-12-21', kind: 'rest' },
    });
    expect(written.statusCode, written.body).toBe(201);
  });

  it('ends the link from either side, removes access and notifies the other side', async () => {
    const { coach, client, relationship } = await linkedPair();
    const ended = await api.call(coach, 'DELETE', `/v1/coach/relationships/${relationship.id}`);
    expect(ended.statusCode).toBe(204);
    expect((await profileOf(client)).coach).toBeNull();
    const note = (
      await api.call(client, 'GET', '/v1/coach/notifications?unread_only=true')
    ).json() as { notifications: { kind: string }[] };
    expect(note.notifications[0]?.kind).toBe('coach_ended');
    expect((await as(coach, 'GET', '/v1/workouts', undefined, client)).statusCode).toBe(403);
    // A client can edit their own plan again and the coach may send a new request later.
    expect(
      (
        await api.call(client, 'PUT', '/v1/planned-sessions/own-again', {
          day: '2026-12-22',
          kind: 'rest',
        })
      ).statusCode,
    ).toBe(201);
    const clientProfile = await profileOf(client);
    expect(
      (
        await api.call(coach, 'POST', '/v1/coach/relationships/request', {
          member_id: clientProfile.member_id,
        })
      ).statusCode,
    ).toBe(201);
  });

  it('removes coaching links, invites and notifications when an account is deleted', async () => {
    const { coach, client, relationship } = await linkedPair();
    await api.call(coach, 'POST', '/v1/coach/invites', {});
    const deleted = await api.call(coach, 'DELETE', '/v1/account');
    expect(deleted.statusCode, deleted.body).toBe(200);
    expect((await profileOf(client)).coach).toBeNull();
    expect(
      await api.db
        .selectFrom('coaching_relationships')
        .select('id')
        .where('id', '=', relationship.id)
        .execute(),
    ).toEqual([]);
    expect(
      await api.db
        .selectFrom('coach_notifications')
        .select('id')
        .where('user_id', '=', coach)
        .execute(),
    ).toEqual([]);
    expect(
      await api.db
        .selectFrom('coach_invites')
        .select('id')
        .where('coach_user_id', '=', coach)
        .execute(),
    ).toEqual([]);
  });

  it('lets the database policy accept act_as only for an active coaching link', async () => {
    const { coach, client } = await linkedPair();
    const outsider = await api.newUser();
    await device(api, client).push({
      workouts: [
        {
          id: 'rls-workout',
          updated_at: '2026-12-18T09:00:00.000000Z',
          data: { started_at: '2026-12-18T09:00:00.000000Z' },
        },
      ],
    });
    const { createUserScope, enterActorContext } = await import('../../db/user-scope.js');
    const scope = createUserScope(api.db);
    enterActorContext(coach);
    const hidden = await scope(outsider, (trx) =>
      trx.selectFrom('workouts').select('id').execute(),
    );
    expect(hidden).toEqual([]);
    const seen = await scope(client, (trx) => trx.selectFrom('workouts').select('id').execute());
    expect(seen).toEqual([{ id: 'rls-workout' }]);
  });
});
