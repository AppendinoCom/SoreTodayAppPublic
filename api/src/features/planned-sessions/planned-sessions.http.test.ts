import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { rowsToBackup } from '../../engine/backup/rows-to-backup.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;

// Wednesday 9 December 2026: its week runs from Monday the 7th to Sunday the 13th.
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-09T08:00:00Z') });
});
afterAll(() => api.close());

const strength = {
  day: '2026-12-07',
  kind: 'strength',
  document: {
    title: 'Upper A',
    minutes: 60,
    reason: 'programNext',
    strength: { source: 'program', programId: 'p', weekNumber: 2, dayId: 'd1', focus: 'upper' },
  },
};

const ids = (body: { sessions: { id: string }[] }) => body.sessions.map((s) => s.id);

describe('planned sessions', () => {
  it('creates, replaces, reads and deletes an item of the weekly plan', async () => {
    const user = await api.newUser();
    const created = await api.call(user, 'PUT', '/v1/planned-sessions/s1', strength);
    expect(created.statusCode).toBe(201);
    expect(created.json()).toMatchObject({ id: 's1', kind: 'strength', sort_order: 0 });
    const first = created.json();

    const replaced = await api.call(user, 'PUT', '/v1/planned-sessions/s1', {
      day: '2026-12-08',
      kind: 'cardio',
      sort_order: 1,
      document: { minutes: 40, reason: 'zone2Base', cardio: { type: 'easy', zone: 2 } },
    });
    expect(replaced.statusCode).toBe(200);
    expect(replaced.json()).toMatchObject({
      day: '2026-12-08',
      kind: 'cardio',
      sort_order: 1,
      created_at: first.created_at,
      document: { minutes: 40, cardio: { type: 'easy', zone: 2 } },
    });
    expect(replaced.json().edited_at > first.edited_at).toBe(true);
    expect(replaced.json().document.strength).toBeUndefined();

    const one = (await api.call(user, 'GET', '/v1/planned-sessions/s1')).json();
    expect(one).toEqual(replaced.json());
    expect((await api.call(user, 'DELETE', '/v1/planned-sessions/s1')).statusCode).toBe(204);
    expect((await api.call(user, 'DELETE', '/v1/planned-sessions/s1')).statusCode).toBe(404);
    expect((await api.call(user, 'GET', '/v1/planned-sessions/s1')).statusCode).toBe(404);
  });

  it("lists this week's items by day and place without a range, any range with one", async () => {
    const user = await api.newUser();
    const put = (id: string, body: object) =>
      api.call(user, 'PUT', `/v1/planned-sessions/${id}`, body);
    await put('cardio', { day: '2026-12-07', kind: 'cardio', sort_order: 1 });
    await put('lift', strength);
    await put('rest', { day: '2026-12-13', kind: 'rest', document: { reason: 'restDay' } });
    await put('before', { day: '2026-12-06', kind: 'rest' });
    await put('after', { day: '2026-12-14', kind: 'rest' });

    const week = (await api.call(user, 'GET', '/v1/planned-sessions')).json();
    expect(ids(week)).toEqual(['lift', 'cardio', 'rest']);
    const byDay = (await api.call(user, 'GET', '/v1/planned-sessions?day=2026-12-14')).json();
    expect(ids(byDay)).toEqual(['after']);
    const range = await api.call(user, 'GET', '/v1/planned-sessions?from=2026-12-06&to=2026-12-07');
    expect(ids(range.json())).toEqual(['before', 'lift', 'cardio']);

    const today = (await api.call(user, 'GET', '/v1/plan/today?day=2026-12-07')).json();
    expect(today.planned_sessions.map((s: { id: string }) => s.id)).toEqual(['lift', 'cardio']);
  });

  it('refuses a bad range, kind, day or detail', async () => {
    const user = await api.newUser();
    const list = (query: string) => api.call(user, 'GET', `/v1/planned-sessions?${query}`);
    const codes = await Promise.all(
      ['from=2026-12-01', 'from=2026-12-02&to=2026-12-01', 'from=2026-12-01&to=2027-02-01'].map(
        async (query) => (await list(query)).json().code,
      ),
    );
    expect(codes).toEqual(['range_incomplete', 'range_reversed', 'range_too_long']);
    expect((await list('day=yesterday')).statusCode).toBe(400);

    const put = (body: object) => api.call(user, 'PUT', '/v1/planned-sessions/x', body);
    const bad = await put({ day: '2026-12-07', kind: 'nap' });
    expect(bad.statusCode).toBe(400);
    expect(bad.headers['content-type']).toContain('application/problem+json');
    expect((await put({ day: '7.12.2026', kind: 'rest' })).statusCode).toBe(400);
    expect((await put({ day: '2026-12-07', kind: 'rest', sort_order: -1 })).statusCode).toBe(400);
    const zone = { day: '2026-12-07', kind: 'cardio', document: { cardio: { zone: 6 } } };
    expect((await put(zone)).statusCode).toBe(400);
  });

  it('reaches every device and the backup, and takes the items devices push', async () => {
    const user = await api.newUser();
    await api.call(user, 'PUT', '/v1/planned-sessions/s1', strength);
    const at = '2026-12-09T10:00:00.000000Z';
    const result = await device(api, user).push({
      planned_sessions: [
        {
          id: 's2',
          updated_at: at,
          data: {
            day: '2026-12-07',
            kind: 'rest',
            sort_order: 1,
            document: { reason: 'restAfterHard', future: { kept: true } },
            created_at: at,
            edited_at: at,
          },
        },
      ],
    });
    expect(result).toMatchObject({ applied: 1, rejected: [] });
    const listed = (await api.call(user, 'GET', '/v1/planned-sessions')).json();
    expect(ids(listed)).toEqual(['s1', 's2']);
    expect(listed.sessions[1].document.future).toEqual({ kept: true });

    const rows = await device(api, user).pullAll();
    const backup = rowsToBackup(rows, '2026-12-09T12:00:00Z');
    expect(backup.plannedSessions?.map((s) => [s.id, s.kind, s.order])).toEqual([
      ['s1', 'strength', 0],
      ['s2', 'rest', 1],
    ]);
    expect(backup.plannedSessions?.[0]?.document).toEqual(strength.document);
  });

  it('keeps the parts of a built session as the last write has them, never puts them back', async () => {
    const user = await api.newUser();
    const target = { kind: 'steady', effort: 4, zoneTo: 2 };
    const cardio = {
      type: 'easy',
      modality: 'bike',
      segments: [{ seconds: 1800, cardio: target }],
    };
    const built = { minutes: 30, reason: 'yourPlan', fixed: true, cardio };
    const day = { day: '2026-12-10', kind: 'cardio' };
    await api.call(user, 'PUT', '/v1/planned-sessions/s1', { ...day, document: built });
    const [stored] = (await device(api, user).pullAll()).planned_sessions ?? [];
    expect(stored?.data?.['document']).toEqual(built);

    // A phone that does not know the parts writes the item back without them.
    const { segments, ...plain } = cardio;
    const push = (at: string, document: object) =>
      api.call(user, 'POST', '/v1/sync/push', {
        rows: {
          planned_sessions: [
            { id: 's1', updated_at: at, data: { ...stored?.data, document, edited_at: at } },
          ],
        },
      });
    const without = await push('2026-12-09T10:00:00.000000Z', { ...built, cardio: plain });
    expect(without.json()).toMatchObject({ applied: 1, rejected: [] });
    const one = (await api.call(user, 'GET', '/v1/planned-sessions/s1')).json();
    expect(one.document).toEqual({ ...built, cardio: plain });

    expect((await push('2026-12-09T10:01:00.000000Z', built)).json().applied).toBe(1);
    const back = (await api.call(user, 'GET', '/v1/planned-sessions/s1')).json();
    expect(back.document.cardio.segments).toEqual(segments);
    const noLength = { ...cardio, segments: [{ cardio: target }] };
    const refused = await push('2026-12-09T10:02:00.000000Z', { ...built, cardio: noLength });
    expect(refused.statusCode).toBe(400);
  });
});
