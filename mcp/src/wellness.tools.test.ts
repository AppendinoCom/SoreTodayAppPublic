import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

// Made-up values only.
let under: ApiUnderTest;
let client: Client;
let userId: string;

beforeAll(async () => {
  under = await startApiUnderTest();
  const lifter = await under.lifter();
  userId = lifter.userId;
  const context = contextFor(
    { apiUrl: 'http://api.test', fetch: under.fetch, now: () => new Date('2026-12-14T08:00:00Z') },
    lifter.readKey,
  );
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
});
afterAll(async () => {
  await client.close();
  await under.api.close();
});

async function call(args: Record<string, unknown> = {}) {
  const result = await client.callTool({ name: 'get_wellness', arguments: args });
  if (result.isError === true) throw new Error(JSON.stringify(result.content));
  return result.structuredContent as Record<string, unknown>;
}

const at = '2026-12-14T07:00:00.000000Z';

describe('get_wellness', () => {
  it("answers how the lifter slept and feels, compact, with the phone's scores", async () => {
    expect(await call()).toEqual({ days: [] });
    const push = await under.api.call(userId, 'POST', '/v1/sync/push', {
      rows: {
        wellness_days: [
          {
            id: '2026-12-14',
            updated_at: at,
            data: {
              day: '2026-12-14',
              document: {
                sleep: { asleepMinutes: 412, deepMinutes: 71, awakenings: 3, hasStages: true },
                hrv: 47.5,
                hrvKind: 'sdnn',
                nightHr: 52.5,
                restingKind: 'night',
                scores: {
                  algorithm: 1,
                  sleep: 74,
                  sleepNeeded: 470,
                  readiness: 66,
                  readinessBand: 'moderate',
                  bodySignalsOff: false,
                  strain: { value: 57, lifting: 16.5, cardio: 17.6 },
                  load: { status: 'steady', lifting: 84, cardio: 37.6, ratio: 1.076, weeks: [] },
                  age: { nights: 3, heartDays: 3, checkIns: 1, factors: [] },
                },
              },
            },
          },
          { id: '2026-12-10', updated_at: at, data: { day: '2026-12-10', document: {} } },
        ],
        wellness_check_ins: [
          {
            id: '2026-12-14',
            updated_at: at,
            data: {
              day: '2026-12-14',
              document: { soreness: 3, rested: 4, stress: 2, answeredAt: at },
            },
          },
        ],
      },
    });
    expect(push.statusCode).toBe(200);

    expect(await call({ day: '2026-12-14' })).toEqual({
      days: [
        {
          day: '2026-12-14',
          sleep: { asleep_minutes: 412, deep_minutes: 71, awakenings: 3 },
          hrv_ms: 47.5,
          hrv_kind: 'sdnn',
          night_hr_bpm: 52.5,
          scores: {
            sleep: 74,
            sleep_needed_minutes: 470,
            readiness: 66,
            readiness_band: 'moderate',
            strain: 57,
            training_load: 'steady',
            training_load_ratio: 1.076,
          },
          check_in: { soreness: 3, rested: 4, stress: 2 },
        },
      ],
    });
    const range = await call({ from: '2026-12-01', to: '2026-12-14' });
    expect((range['days'] as { day: string }[]).map((d) => d.day)).toEqual([
      '2026-12-14',
      '2026-12-10',
    ]);
  });

  it('says what the lifter chose for the day, so a model can tell a lighter Monday', async () => {
    const day = (id: string) => ({ id, updated_at: at, data: { day: id, document: {} } });
    const answer = (id: string, value: unknown) => ({
      id: `readinessPlan.${id}`,
      updated_at: at,
      data: { value },
    });
    const push = await under.api.call(userId, 'POST', '/v1/sync/push', {
      rows: {
        wellness_days: [day('2026-12-07'), day('2026-12-08'), day('2026-12-09')],
        settings: [
          answer('2026-12-07', {
            level: 'lighter',
            choice: 'lighter',
            band: 'low',
            score: 24,
            confidence: 'full',
            at,
          }),
          answer('2026-12-08', { level: 'hold', choice: 'hold', auto: true }),
          answer('2026-12-09', { choice: 'lighter' }),
        ],
      },
    });
    expect(push.statusCode).toBe(200);
    expect(await call({ from: '2026-12-07', to: '2026-12-09' })).toEqual({
      days: [
        { day: '2026-12-09' },
        { day: '2026-12-08', plan: { choice: 'hold', offered: 'hold', applied_by_app: true } },
        { day: '2026-12-07', plan: { choice: 'lighter', offered: 'lighter' } },
      ],
    });
    const tools = await client.listTools();
    const described = tools.tools.find((t) => t.name === 'get_wellness')?.description ?? '';
    expect(described).toContain('plan');
    expect(described).toContain('lighter');
  });

  it('passes on a range the API refuses', async () => {
    const result = await client.callTool({
      name: 'get_wellness',
      arguments: { from: '2026-12-14', to: '2026-12-01' },
    });
    expect(result.isError).toBe(true);
    expect(JSON.stringify(result.content)).toContain('range_reversed');
  });
});
