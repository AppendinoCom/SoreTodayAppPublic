import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';
import { toolClient, type ToolClient } from './testing/tool-client.js';

let under: ApiUnderTest;
let lifter: ToolClient;

beforeAll(async () => {
  under = await startApiUnderTest();
  lifter = await toolClient(under, (await under.lifter()).writeKey);
});
afterAll(async () => {
  await lifter.close();
  await under.api.close();
});

const today = () => new Date().toISOString().slice(0, 10);

describe('statistics', () => {
  it.each([
    ...['training', 'progress', 'muscles', 'recovery', 'exercises', 'records', 'record_events'],
    ...['cardio', 'body_weight', 'body_measurements'],
  ])('answers the view %s, for a new account too', async (view) => {
    expect(Object.keys(await lifter.call('training_stats', { view })).length).toBeGreaterThan(0);
  });
});

describe('workouts', () => {
  it('sums a workout up, moves it and deletes it', async () => {
    const { id } = await lifter.call('start_workout', {
      name: 'Push',
      started_at: '2026-12-01T08:00:00Z',
      completed_at: '2026-12-01T09:00:00Z',
    });
    const set = { workout_id: id, exercise_id: 'lib.bench-press', weight: 80, reps: 8 };
    await lifter.call('log_set', set);
    const read = await lifter.call('get_workout', { workout_id: id, summary: true });
    expect(read).toMatchObject({ name: 'Push', summary: { totals: { work_sets: 1 } } });

    const moved = await lifter.call('change_workout', {
      ...{ workout_id: id, name: 'Push A', started_at: '2026-12-02T08:00:00Z' },
    });
    expect(moved).toMatchObject({ name: 'Push A', duration_seconds: 3600 });
    await lifter.call('delete_workout', { workout_id: id });
    expect(await lifter.call('list_workouts')).toMatchObject({ workouts: [] });
  });

  it('logs a run and keeps notes on an exercise', async () => {
    const run = await lifter.call('log_cardio', {
      ...{ activity: 'run', started_at: '2026-12-03T07:00:00Z', seconds: 1800, meters: 5000 },
      details: { hr: 150 },
    });
    expect(run['workout_id']).toEqual(expect.any(String));

    const on = { exercise_id: 'lib.bench-press' };
    const { notes } = await lifter.call('write_exercise_note', { ...on, text: 'Feet flat' });
    const [note] = notes as { id: string }[];
    await lifter.call('write_exercise_note', { ...on, note_id: note?.id, text: 'Feet flat, arch' });
    expect(await lifter.call('list_exercise_notes', on)).toMatchObject({
      notes: [{ text: 'Feet flat, arch' }],
    });
  });

  it('deletes a routine', async () => {
    const { id } = await lifter.call('create_routine', { name: 'Old' });
    await lifter.call('delete_routine', { routine_id: id });
    expect(await lifter.call('list_routines')).toEqual({ routines: [] });
  });
});

describe('planning', () => {
  it('keeps exactly the workout it suggested', async () => {
    const wish = { minutes: 45, focus: 'upper', gym_id: null, again_today: true };
    const shown = await lifter.call('suggest_workout', wish);
    const exercises = shown['exercises'] as { exercise_id: string }[];
    expect(exercises.length).toBeGreaterThan(1);

    const taken = { ...wish, action: 'save_as_routine' };
    const { routine_id } = await lifter.call('use_suggested_workout', taken);
    const routine = await lifter.call('get_routine', { routine_id });
    const slots = routine['slots'] as { exercise: string }[];
    expect(slots.map(({ exercise }) => exercise)).toEqual(
      expect.arrayContaining(exercises.map(({ exercise_id }) => exercise_id)),
    );

    const week = await lifter.call('set_routine_weekday', { weekday: 'Tuesday', routine_id });
    expect((week['every_week'] as unknown[])[1]).toMatchObject({ weekday: 'Tuesday', routine_id });
    const started = await lifter.call('use_suggested_workout', { ...wish, action: 'start' });
    expect(started['workout_id']).toEqual(expect.any(String));
    await lifter.call('finish_workout', { workout_id: started['workout_id'] });
  });

  it('shows the week the planner suggests and keeps it', async () => {
    expect((await lifter.call('suggest_week'))['days']).toHaveLength(7);
    expect((await lifter.call('accept_suggested_week'))['days']).toHaveLength(7);
  });
});

describe('gyms', () => {
  it('adds a gym from the ids of the equipment and trains there', async () => {
    const { equipment, ready_made } = await lifter.call('list_gym_equipment');
    const ids = Object.values(equipment as Record<string, object>).flatMap(Object.keys);
    expect(ids).toContain('dumbbell');
    expect(ready_made).not.toEqual([]);

    const home = await lifter.call('save_gym', { name: 'Home', equipment: ['dumbbell'] });
    const changed = await lifter.call('save_gym', { gym_id: home['id'], note: 'Garage' });
    expect(changed).toMatchObject({ name: 'Home', note: 'Garage', equipment: ['dumbbell'] });
    await lifter.call('choose_gym', { travel: 'hotel' });
    await lifter.call('choose_gym', { gym_id: home['id'] });
    expect(await lifter.call('list_gyms')).toMatchObject({ trains_at: { name: 'Home' } });
    await expect(lifter.call('choose_gym')).rejects.toThrow('gym_id');
  });
});

describe('the body', () => {
  it('logs a measurement and the morning check-in, and answers Readiness', async () => {
    await lifter.call('log_body_measurement', { kind: 'waist', value: 82, day: today() });
    expect(await lifter.call('list_body_measurements')).toMatchObject({
      measurements: [{ kind: 'waist', value: 82, unit: 'cm' }],
    });
    const night = { bedtime: '23:05', wake_time: '07:00', sleep_quality: 4 };
    const day = { soreness: 2, rested: 4, stress: 1, ...night };
    expect(await lifter.call('answer_check_in', day)).toMatchObject({ check_in: day });
    expect(await lifter.call('get_readiness')).toMatchObject({ offer: null });
  });

  it('tells the unit the lifter reads weights in', async () => {
    expect(await lifter.call('get_training_profile')).toMatchObject({ weight_unit: 'kg' });
  });
});
