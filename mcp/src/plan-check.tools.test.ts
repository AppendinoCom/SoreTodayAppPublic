import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
let client: Client;

beforeAll(async () => {
  under = await startApiUnderTest();
  const { writeKey } = await under.lifter();
  const context = contextFor({ apiUrl: 'http://api.test', fetch: under.fetch }, writeKey);
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
});
afterAll(async () => {
  await client.close();
  await under.api.close();
});

async function call(name: string, args: Record<string, unknown> = {}) {
  const result = await client.callTool({ name, arguments: args });
  expect(result.isError, JSON.stringify(result.content)).not.toBe(true);
  return result.structuredContent as Record<string, unknown>;
}

describe('the plan check through MCP', () => {
  it('says there is no plan to check', async () => {
    expect(await call('check_plan')).toMatchObject({ plan: null });
  });

  it('checks a routine in the words of the app, with what feeds a finding', async () => {
    const press = { name: 'Bench Press', primary_muscles: ['Chest'] };
    const { id: exercise } = await call('create_exercise', press);
    const slots = [{ id: 's1', exercise, sets: [{ x: 13, reps: '8', rest: 90 }] }];
    const { id: routine_id } = await call('create_routine', { name: 'Push', slots });
    const check = await call('check_plan', { routine_id });
    expect(check).toMatchObject({
      plan: { kind: 'routine', name: 'Push' },
      findings: [
        {
          check: 'Sets per muscle per session',
          status: 'worth_a_look',
          title: 'Chest: 13 sets on Push',
          fix: 'Move about 2 sets for Chest from Push to another day.',
          fed_by: ['Bench Press: 13'],
        },
      ],
      on_target: ['Session size'],
    });
    expect(check['typical_week']).toMatchObject({
      sets_per_muscle: { Chest: '13 (for the goal 0–11)' },
      days: ['Push: 13 sets, 30 min'],
    });
  });

  it('has nothing to say of a routine without exercises', async () => {
    const { id: routine_id } = await call('create_routine', { name: 'New', slots: [] });
    const check = await call('check_plan', { routine_id });
    expect(check['empty']).toContain('nothing to check');
    expect(check).not.toHaveProperty('typical_week');
  });
});
