import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
let client: Client;
let userId: string;

beforeAll(async () => {
  under = await startApiUnderTest();
  const lifter = await under.lifter();
  userId = lifter.userId;
  const { writeKey } = lifter;
  const context = contextFor(
    { apiUrl: 'http://api.test', fetch: under.fetch, now: () => new Date('2026-12-06T08:00:00Z') },
    writeKey,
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

async function call(name: string, args: Record<string, unknown> = {}) {
  const result = await client.callTool({ name, arguments: args });
  if (result.isError === true) throw new Error(JSON.stringify(result.content));
  return result.structuredContent as Record<string, unknown>;
}

describe('MCP tools against the API', () => {
  it('builds a routine, trains it, and reads history and volume back', async () => {
    const found = await call('search_exercises', { query: 'bench press', limit: 3 });
    const bench = (found['exercises'] as { id: string }[])[0]?.id ?? '';
    expect(bench).toMatch(/^lib\./);

    const own = await call('create_exercise', {
      name: 'Landmine Press',
      primary_muscles: ['Shoulders'],
    });
    expect(own).toMatchObject({ name: 'Landmine Press', source: 'own' });
    const again = await call('search_exercises', { query: 'landmine press' });
    expect(again['exercises']).toContainEqual(expect.objectContaining({ id: own['id'] }));

    const routine = await call('create_routine', {
      name: 'Push',
      slots: [{ id: 's1', exercise: bench, sets: [{ x: 3, reps: '8', rir: 2 }] }],
    });
    expect(routine).toMatchObject({ name: 'Push', slots: [{ id: 's1', exercise: bench }] });
    const routineId = routine['id'] as string;
    await call('update_routine', {
      routine_id: routineId,
      name: 'Push A',
      note: 'Arch, feet flat',
    });
    expect(await call('list_routines')).toMatchObject({
      routines: [{ id: routineId, name: 'Push A', slots: 1 }],
    });
    expect(await call('get_routine', { routine_id: routineId })).toMatchObject({
      name: 'Push A',
      note: 'Arch, feet flat',
    });

    const workout = await call('start_workout', { routine_id: routineId });
    const workoutId = workout['id'] as string;
    const warmup = await call('log_set', {
      workout_id: workoutId,
      exercise_id: bench,
      slot_id: 's1',
      type: 'warmup',
      weight: 40,
      reps: 10,
    });
    const work = await call('log_set', {
      workout_id: workoutId,
      exercise_id: bench,
      slot_id: 's1',
      weight: 80,
      reps: 8,
      rir: 2,
    });
    await call('change_set', { set_id: work['id'], reps: 9 });
    await call('remove_set', { set_id: warmup['id'] });
    const paused = await call('pause_workout', { workout_id: workoutId });
    expect(paused['paused_since']).toBeDefined();
    const resumed = await call('resume_workout', { workout_id: workoutId });
    expect(resumed['paused_since']).toBeUndefined();
    await call('finish_workout', { workout_id: workoutId });
    await call('note_workout', { workout_id: workoutId, note: 'Bar speed good' });

    const detail = await call('get_workout', { workout_id: workoutId });
    expect(detail['completed_at']).toBeDefined();
    expect(detail['note']).toBe('Bar speed good');
    expect(detail['exercises']).toEqual([
      expect.objectContaining({
        slot_id: 's1',
        sets: [{ id: work['id'], type: 'working', index: 0, weight: 80, reps: 9, rir: 2 }],
      }),
    ]);

    const history = await call('exercise_history', { exercise_id: bench });
    expect(history).toMatchObject({ session_count: 1, records: { heaviestWeight: { value: 80 } } });
    const volume = await call('weekly_volume', { weeks: 1 });
    expect(JSON.stringify(volume)).toContain('directSets');
    const cardio = await call('weekly_cardio', { weeks: 1 });
    // The current week comes even without cardio in it.
    expect(cardio).toMatchObject({ weeks: [{ seconds: 0, meters: 0, exercises: [] }] });
  });

  it('logs a workout done earlier as finished in one step', async () => {
    const workout = await call('start_workout', {
      name: 'Forgot to log',
      started_at: '2026-12-05T17:00:00Z',
      completed_at: '2026-12-05T18:00:00Z',
    });
    expect(workout).toMatchObject({ name: 'Forgot to log' });
    expect(JSON.stringify(workout)).toContain('2026-12-05T18:00');
  });

  it('refuses a warm-up with an RIR', async () => {
    const workout = await call('start_workout', {});
    const result = await client.callTool({
      name: 'log_set',
      arguments: {
        workout_id: workout['id'],
        exercise_id: 'lib.squat',
        type: 'warmup',
        reps: 5,
        rir: 3,
      },
    });
    expect(result.isError).toBe(true);
    expect(JSON.stringify(result.content)).toContain('rir_on_warmup');
  });

  it('logs body weight for today and lists it', async () => {
    expect(await call('log_body_weight', { kilograms: 82.4 })).toMatchObject({
      day: '2026-12-06',
      kilograms: 82.4,
    });
    expect(await call('list_body_weights')).toMatchObject({
      weigh_ins: [{ day: '2026-12-06', kilograms: 82.4 }],
    });
  });

  it('lists body measurements with their units', async () => {
    expect(await call('list_body_measurements')).toEqual({ measurements: [] });
    for (const [kind, value] of [
      ['waist', 84.5],
      ['body_fat', 18],
    ] as const) {
      const body = { day: '2026-12-05', kind, value };
      const response = await under.api.call(userId, 'POST', '/v1/body-measurements', body);
      expect(response.statusCode).toBe(201);
    }
    expect(await call('list_body_measurements', { kind: 'body_fat' })).toEqual({
      measurements: [
        { id: expect.any(String), day: '2026-12-05', kind: 'body_fat', value: 18, unit: 'percent' },
      ],
    });
    expect(await call('list_body_measurements')).toMatchObject({
      measurements: [
        { kind: 'body_fat', unit: 'percent' },
        { kind: 'waist', value: 84.5, unit: 'cm' },
      ],
    });
  });

  it('shows the plan of the day and the programs, empty for a new lifter', async () => {
    expect(await call('list_programs')).toEqual({ programs: [] });
    const today = await call('plan_today', { day: '2026-12-07' });
    expect(today).toMatchObject({ day: '2026-12-07', program: null });
    const missing = await client.callTool({ name: 'get_program', arguments: { program_id: 'x' } });
    expect(missing.isError).toBe(true);
    expect(JSON.stringify(missing.content)).toContain('404');
  });

  it('shows the kind of each program week, explicit or read from its label', async () => {
    const at = '2026-12-05T10:00:00.000000Z';
    const program = {
      id: 'block',
      name: 'Block',
      days: [{ id: 'd1', name: 'Upper', slots: [{ id: 'd1.1', exercise: 'lib.bench-press' }] }],
      weeks: [
        { label: 'Intro Week' },
        { label: 'Week 2' },
        { label: 'Deload Week', kind: 'normal' },
        { kind: 'deload' },
      ],
    };
    const pushed = await under.api.call(userId, 'POST', '/v1/sync/push', {
      rows: {
        programs: [
          {
            id: 'block',
            updated_at: at,
            data: { name: 'Block', document: program, original: null },
          },
        ],
        program_runs: [
          {
            id: 'block',
            updated_at: at,
            data: { cycle: 1, is_active: true, started_at: at, paused_at: null },
          },
        ],
      },
    });
    expect(pushed.json()).toMatchObject({ rejected: [] });
    expect(await call('get_program', { program_id: 'block' })).toMatchObject({
      weeks: [
        { week: 1, label: 'Intro Week', kind: 'intro' },
        { week: 2, label: 'Week 2', kind: 'normal' },
        { week: 3, label: 'Deload Week', kind: 'normal' },
        { week: 4, kind: 'deload' },
      ],
    });
    expect(await call('plan_today', { day: '2026-12-07' })).toMatchObject({
      program: { program_id: 'block', week_number: 1, day_id: 'd1', week_kind: 'intro' },
    });

    const skipped = await call('skip_program_day', {
      program_id: 'block',
      week_number: 1,
      day_id: 'd1',
    });
    expect(skipped).toMatchObject({
      skipped: [{ week_number: 1, day_id: 'd1' }],
      next: { week_number: 2, day_id: 'd1' },
    });
    const days = await call('list_program_run_days', { program_id: 'block' });
    expect(days).toMatchObject({
      weeks: [{ week_number: 1, days: [{ day_id: 'd1', status: 'skipped' }] }, {}, {}, {}],
    });
    const back = await call('unskip_program_days', {
      program_id: 'block',
      days: [{ week_number: 1, day_id: 'd1' }],
    });
    expect(back).toMatchObject({ next: { week_number: 1, day_id: 'd1' } });
  });

  it('files routines in folders, renames, reorders and deletes a folder', async () => {
    const push = await call('create_routine_folder', { name: 'Push' });
    const pull = await call('create_routine_folder', { name: 'Pull' });
    const routine = await call('create_routine', { name: 'Rows', folder_id: pull['id'] });
    expect(routine).toMatchObject({ name: 'Rows', folder_id: pull['id'] });
    await call('update_routine_folder', {
      folder_id: pull['id'],
      name: 'Pull days',
      sort_order: 0,
    });
    await call('update_routine_folder', { folder_id: push['id'], sort_order: 1 });
    const listed = await call('list_routine_folders');
    expect(listed['folders']).toEqual([
      { id: pull['id'], name: 'Pull days', routine_ids: [routine['id']] },
      { id: push['id'], name: 'Push', routine_ids: [] },
    ]);
    expect(await call('delete_routine_folder', { folder_id: pull['id'] })).toEqual({
      removed: pull['id'],
    });
    const after = await call('get_routine', { routine_id: routine['id'] });
    expect(after['folder_id']).toBeUndefined();
    const refused = await client.callTool({
      name: 'update_routine',
      arguments: { routine_id: routine['id'], folder_id: 'nope' },
    });
    expect(refused.isError).toBe(true);
  });

  it('plans a week of strength, cardio and rest, changes an item and removes one', async () => {
    const lift = await call('plan_session', {
      day: '2026-12-01',
      kind: 'strength',
      title: 'Upper A',
      minutes: 60,
      reason: 'added',
      strength: { source: 'routine', routineId: 'r1', focus: 'upper' },
    });
    expect(lift).toMatchObject({ day: '2026-12-01', kind: 'strength', order: 0, title: 'Upper A' });
    expect(lift['id']).toMatch(/^[0-9a-f-]{36}$/);
    const ride = await call('plan_session', {
      day: '2026-12-01',
      kind: 'cardio',
      sort_order: 1,
      minutes: 30,
      cardio: { type: 'easy', modality: 'bike', zone: 2 },
    });
    await call('plan_session', { session_id: 'rest-1', day: '2026-12-02', kind: 'rest' });
    await call('plan_session', { day: '2026-12-08', kind: 'rest' });

    const changed = await call('plan_session', { session_id: lift['id'], minutes: 45 });
    expect(changed).toMatchObject({ title: 'Upper A', minutes: 45, strength: { routineId: 'r1' } });

    const week = await call('get_week_plan');
    expect(week['sessions']).toEqual([
      { ...changed },
      {
        id: ride['id'],
        day: '2026-12-01',
        kind: 'cardio',
        order: 1,
        minutes: 30,
        cardio: { type: 'easy', modality: 'bike', zone: 2 },
      },
      { id: 'rest-1', day: '2026-12-02', kind: 'rest', order: 0 },
    ]);
    const next = await call('get_week_plan', { day: '2026-12-09' });
    expect((next['sessions'] as unknown[]).length).toBe(1);
    const range = await call('get_week_plan', { from: '2026-12-02', to: '2026-12-08' });
    expect((range['sessions'] as { day: string }[]).map((s) => s.day)).toEqual([
      '2026-12-02',
      '2026-12-08',
    ]);
    const today = await call('plan_today', { day: '2026-12-02' });
    expect(today['planned_sessions']).toEqual([
      { id: 'rest-1', day: '2026-12-02', kind: 'rest', order: 0 },
    ]);

    expect(await call('remove_planned_session', { session_id: 'rest-1' })).toEqual({
      removed: 'rest-1',
    });
    const run = await call('plan_activity', {
      day: '2026-12-03',
      type: 'run',
      distance_km: 10,
      effort: 'hard',
    });
    expect(run).toMatchObject({
      day: '2026-12-03',
      kind: 'cardio',
      reason: 'yourPlan',
      fixed: true,
      activity: { type: 'run', distanceKm: 10, effort: 'hard' },
    });
    const skipped = await call('plan_activity', {
      session_id: run['id'],
      day: '2026-12-03',
      type: 'run',
      distance_km: 10,
      skipped: true,
    });
    expect(skipped).toMatchObject({ id: run['id'], activity: { skipped: true } });
    const rest = await call('plan_activity', { day: '2026-12-04', type: 'rest' });
    expect(rest).toMatchObject({ kind: 'rest', fixed: true });

    const weekly = await call('plan_activity', {
      day: '2026-12-09',
      type: 'ride',
      minutes: 90,
      importance: 'key',
      repeat_weekly: true,
    });
    expect(weekly).toMatchObject({ activity: { importance: 'key', repeat: { every: 'week' } } });
    const seriesId = weekly['id'] as string;
    const skipWeek = await call('plan_activity', {
      session_id: `${seriesId}@2026-12-16`,
      day: '2026-12-16',
      type: 'ride',
      skipped: true,
    });
    expect(skipWeek).toMatchObject({
      series_id: seriesId,
      activity: { importance: 'key', skipped: true },
    });
    const rides = (await call('get_week_plan', { from: '2026-12-08', to: '2026-12-24' })) as {
      sessions: Record<string, unknown>[];
    };
    const ofSeries = rides.sessions.filter((s) => s['series_id'] === seriesId);
    expect(
      ofSeries.map((s) => [s['day'], (s['activity'] as { skipped?: boolean }).skipped]),
    ).toEqual([
      ['2026-12-09', undefined],
      ['2026-12-16', true],
      ['2026-12-23', undefined],
    ]);

    const incomplete = await client.callTool({ name: 'plan_session', arguments: { kind: 'rest' } });
    expect(incomplete.isError).toBe(true);
    const zone = await client.callTool({
      name: 'plan_session',
      arguments: { day: '2026-12-03', kind: 'cardio', cardio: { zone: 7 } },
    });
    expect(zone.isError).toBe(true);
  });

  it('keeps the parts of a built session until its length or its way changes', async () => {
    const part = (kind: string, seconds: number) => ({ seconds, cardio: { kind, effort: 4 } });
    const segments = [part('warmup', 300), part('steady', 1200)];
    const day = '2027-01-05';
    const { id: session_id } = await call('plan_activity', { day, type: 'run', minutes: 25 });
    const partsAfter = async (tool: string, change: object) => {
      const item = await call(tool, { session_id, day, ...change });
      return (item['cardio'] as { segments?: unknown }).segments;
    };
    const built = { cardio: { segments } };
    expect(await partsAfter('plan_session', built)).toEqual(segments);
    expect(await partsAfter('plan_activity', { type: 'run', done: true })).toEqual(segments);
    expect(await partsAfter('plan_session', { minutes: 40 })).toBeUndefined();
    await partsAfter('plan_session', built);
    expect(await partsAfter('plan_activity', { type: 'ride' })).toBeUndefined();
  });

  it('reads and changes the training goal', async () => {
    expect(await call('get_training_profile')).toMatchObject({ goal: null });
    const changed = await call('update_training_profile', { goal: 'getStronger' });
    expect(changed).toMatchObject({ goal: 'getStronger' });
    expect(await call('get_training_profile')).toMatchObject({ goal: 'getStronger' });
    const cleared = await call('update_training_profile', { goal: null });
    expect(cleared).toMatchObject({ goal: null });
  });
});
