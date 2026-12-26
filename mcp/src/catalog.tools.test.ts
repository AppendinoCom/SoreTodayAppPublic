import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { testPlanCatalog } from '../../api/src/testing/plan-catalog.js';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
const clients: Client[] = [];

/** Calls tools as a new lifter, with a key of the scope asked for. */
async function lifter(scope: 'read' | 'write' = 'write') {
  const { readKey, writeKey } = await under.lifter();
  const context = contextFor(
    { apiUrl: 'http://api.test', fetch: under.fetch },
    scope === 'read' ? readKey : writeKey,
  );
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  const client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
  clients.push(client);
  return async (name: string, args: Record<string, unknown> = {}) => {
    const result = await client.callTool({ name, arguments: args });
    if (result.isError === true) throw new Error(JSON.stringify(result.content));
    return result.structuredContent as Record<string, unknown>;
  };
}

beforeAll(async () => {
  under = await startApiUnderTest({ dependencies: { planCatalog: testPlanCatalog() } });
});
afterAll(async () => {
  for (const client of clients) await client.close();
  await under.api.close();
});

const ids = (found: Record<string, unknown>) =>
  (found['plans'] as { id: string }[]).map((plan) => plan.id);

describe('ready-made plans', () => {
  it('are found by what the lifter wants, a few at a time', async () => {
    const call = await lifter('read');
    const all = await call('find_ready_plans');
    expect(ids(all)).toEqual(['waves', 'starter-2', 'folder-2', 'push']);
    expect(all).not.toHaveProperty('more');
    expect((all['plans'] as unknown[])[0]).toEqual({
      ...{ id: 'waves', name: 'Waves', type: 'program', weeks: 3, days_per_week: '1' },
      levels: ['intermediate'],
    });
    const some = await call('find_ready_plans', { types: ['program', 'routines'], limit: 1 });
    expect([ids(some), some['more']]).toEqual([['waves'], 3]);
    const wanted = { query: 'two days', days_per_week: [2, 3], levels: ['beginner'] };
    expect(ids(await call('find_ready_plans', wanted))).toEqual(['starter-2']);
  });

  it('are shown a week at a time, each set in a line', async () => {
    const call = await lifter('read');
    const first = await call('get_ready_plan', { plan_id: 'waves' });
    expect(first).toMatchObject({ week: 1, week_list: ['1', '2', '3 · Deload'] });
    const plan = await call('get_ready_plan', { plan_id: 'waves', week: 2 });
    expect(plan['week']).toBe(2);
    expect(plan).not.toHaveProperty('week_list');
    const [day, rest] = plan['days'] as [{ slots: unknown[] }, unknown];
    expect(day.slots[1]).toMatchObject({ exercise: 'Row', sets: ['1 x 5, 80%'] });
    expect(rest).toEqual({ id: 'rest', name: 'Rest', rest: true });
    const folder = await call('get_ready_plan', { plan_id: 'folder-2' });
    expect(folder).not.toHaveProperty('week_list');
    expect(folder['techniques']).toContainEqual(
      expect.objectContaining({ id: 'myo', name: 'Myo-reps' }),
    );
    await expect(call('get_ready_plan', { plan_id: 'secret' })).rejects.toThrow(/not_found/);
  });

  it('become the lifter’s own with a write key', async () => {
    const reader = await lifter('read');
    await expect(reader('add_ready_plan', { plan_id: 'waves' })).rejects.toThrow(/only read/);
    const call = await lifter();
    expect(await call('add_ready_plan', { plan_id: 'waves' })).toMatchObject({
      ...{ outcome: 'started', program_id: 'waves' },
    });
    expect(await call('add_ready_plan', { plan_id: 'waves' })).toMatchObject({
      outcome: 'already_owned',
    });
    const one = await call('add_ready_plan', { plan_id: 'folder-2', day_id: 'd2' });
    expect(one['routine_ids']).toHaveLength(1);
    const { routines } = await call('list_routines');
    expect(routines).toMatchObject([{ name: 'Pull #2' }]);
    const owned = ((await call('find_ready_plans'))['plans'] as { owned?: boolean }[]).map(
      (plan) => plan.owned,
    );
    expect(owned).toEqual([true, undefined, true, undefined]);
  });

  it('are read back a week at a time once they are a program', async () => {
    const call = await lifter();
    await call('add_ready_plan', { plan_id: 'waves' });
    const program = await call('get_program', { program_id: 'waves', week: 3 });
    expect(program['weeks']).toHaveLength(3);
    const document = program['document'] as { weeks: { kind?: string; label?: string }[] };
    expect(document.weeks).toHaveLength(1);
    const whole = await call('get_program', { program_id: 'waves' });
    expect((whole['document'] as { weeks: unknown[] }).weeks[2]).toEqual(document.weeks[0]);
  });
});

describe('planned percentages', () => {
  it('are written with a routine and read with the weight they mean', async () => {
    const call = await lifter();
    const bench = 'lib.0025';
    const pause = await call('create_exercise', {
      ...{ name: 'Pause Bench', primary_muscles: ['Chest'], equipment: ['barbell'] },
    });
    const slots = [
      {
        exercise: bench,
        warmups: [{ reps: '15', intensity: 'empty bar' }],
        sets: [{ x: 3, reps: '5', percent: '75' }],
      },
      { exercise: pause['id'], percentOf: bench, sets: [{ reps: '3', percent: '70-80', rir: 2 }] },
    ];
    const made = await call('create_routine', { name: 'Bench', slots });
    expect(made['slots']).toMatchObject(slots);
    // Nothing is logged yet, so there is no maximum to count from.
    expect(made['percent_weights']).toEqual([
      { exercise_id: bench, one_rep_max_kg: null },
      { exercise_id: pause['id'], max_of: bench, one_rep_max_kg: null },
    ]);
    const workout = await call('start_workout', { routine_id: made['id'] });
    const set = { workout_id: workout['id'], exercise_id: bench, weight: 100, reps: 1, rir: 0 };
    await call('log_set', set);
    await call('finish_workout', { workout_id: workout['id'] });
    const read = await call('get_routine', { routine_id: made['id'] });
    expect(read['percent_weights']).toEqual([
      { exercise_id: bench, one_rep_max_kg: 100, kg: { '75%': '75' } },
      { exercise_id: pause['id'], max_of: bench, one_rep_max_kg: 100, kg: { '70-80%': '70-80' } },
    ]);
    const wrong = { name: 'Wrong', slots: [{ exercise: bench, sets: [{ percent: 'heavy' }] }] };
    await expect(call('create_routine', wrong)).rejects.toThrow(/percentage/);
  });
});
