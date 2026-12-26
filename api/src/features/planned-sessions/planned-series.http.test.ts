import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;

// Wednesday 9 December 2026.
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock('2026-12-09T08:00:00Z') });
});
afterAll(() => api.close());

const everyWednesday = {
  day: '2026-12-09',
  kind: 'cardio',
  document: {
    minutes: 90,
    reason: 'yourPlan',
    fixed: true,
    activity: { type: 'ride', effort: 'moderate', importance: 'key', repeat: { every: 'week' } },
  },
};

type Listed = { sessions: { id: string; day: string; document: Record<string, unknown> }[] };

describe('a weekly series of the plan', () => {
  it('lists each week of it, one week skipped on its own, never the template', async () => {
    const user = await api.newUser();
    await api.call(user, 'PUT', '/v1/planned-sessions/ride', everyWednesday);
    const skipped = await api.call(user, 'PUT', '/v1/planned-sessions/ride@2026-12-16', {
      day: '2026-12-16',
      kind: 'cardio',
      document: {
        ...everyWednesday.document,
        seriesId: 'ride',
        activity: { type: 'ride', importance: 'key', skipped: true },
      },
    });
    expect(skipped.statusCode).toBe(201);

    const listed = (
      await api.call(user, 'GET', '/v1/planned-sessions?from=2026-12-07&to=2026-12-27')
    ).json() as Listed;
    expect(listed.sessions.map((s) => [s.id, s.day])).toEqual([
      ['ride@2026-12-09', '2026-12-09'],
      ['ride@2026-12-16', '2026-12-16'],
      ['ride@2026-12-23', '2026-12-23'],
    ]);
    const [first, second] = listed.sessions;
    expect(first?.document).toMatchObject({
      seriesId: 'ride',
      activity: { type: 'ride', importance: 'key' },
    });
    expect((first?.document['activity'] as Record<string, unknown>)['repeat']).toBeUndefined();
    expect(second?.document).toMatchObject({ activity: { skipped: true } });
  });

  it('stops where the template says it ends', async () => {
    const user = await api.newUser();
    await api.call(user, 'PUT', '/v1/planned-sessions/ride', {
      ...everyWednesday,
      document: {
        ...everyWednesday.document,
        activity: { type: 'ride', repeat: { every: 'week', until: '2026-12-20' } },
      },
    });
    const listed = (
      await api.call(user, 'GET', '/v1/planned-sessions?from=2026-12-07&to=2026-12-31')
    ).json() as Listed;
    expect(listed.sessions.map((s) => s.day)).toEqual(['2026-12-09', '2026-12-16']);
  });
});
