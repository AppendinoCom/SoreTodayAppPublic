import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
beforeAll(async () => {
  api = await startTestApi({ now: tickingClock() });
});
afterAll(() => api.close());

const idsOf = async (user: string, query: string) => {
  const answer = await api.call(user, 'GET', `/v1/workouts?${query}`);
  expect(answer.statusCode).toBe(200);
  return (answer.json() as { workouts: { id: string }[] }).workouts.map(({ id }) => id);
};

async function withWorkouts(starts: Record<string, string>) {
  const user = await api.newUser();
  for (const [id, startedAt] of Object.entries(starts)) {
    const answer = await api.call(user, 'POST', '/v1/workouts', {
      id,
      started_at: startedAt,
      completed_at: new Date(Date.parse(startedAt) + 1_800_000).toISOString(),
    });
    expect(answer.statusCode).toBe(201);
  }
  return user;
}

describe('the workouts of some days', () => {
  const starts = {
    sunday: '2026-12-06T18:00:00.000Z',
    monday: '2026-12-07T06:00:00.000Z',
    late: '2026-12-13T22:30:00.000Z',
    after: '2026-12-14T07:00:00.000Z',
  };

  it('are the ones from the first day to the end of the last', async () => {
    const user = await withWorkouts(starts);
    expect(await idsOf(user, 'from=2026-12-07&to=2026-12-13')).toEqual(['late', 'monday']);
    expect(await idsOf(user, 'from=2026-12-13')).toEqual(['after', 'late']);
    expect(await idsOf(user, 'to=2026-12-06')).toEqual(['sunday']);
    expect(await idsOf(user, 'from=2026-12-07&to=2026-12-13&limit=1')).toEqual(['late']);
  });

  it("begin and end where the lifter's days do", async () => {
    const user = await withWorkouts(starts);
    await device(api, user).push({
      settings: [
        {
          id: 'calendar.utcOffsetMinutes',
          updated_at: '2026-12-05T10:00:00.000000Z',
          data: { value: 120 },
        },
      ],
    });
    // 22:30 UTC on Sunday is half past midnight on Monday there.
    expect(await idsOf(user, 'from=2026-12-07&to=2026-12-13')).toEqual(['monday']);
    expect(await idsOf(user, 'from=2026-12-14')).toEqual(['after', 'late']);
  });

  it('are refused for a day that is not one', async () => {
    const user = await api.newUser();
    const answer = await api.call(user, 'GET', '/v1/workouts?from=yesterday');
    expect(answer.statusCode).toBe(400);
  });
});
