import { describe, expect, it, vi } from 'vitest';
import type { LoggedSet, Workout } from '../../api/types';
import { activityOf, isCardioOnly, type ActivityFor } from '../../cardio/activityOf';
import { TEST_CATALOGUE } from '../../cardio/testCatalogue';
import type { CardioActivity } from '../../cardio/types';
import { extraSets, phasesOf } from './cardioRow';
import { cardioSetForm, cardioSetWrite, saveCardioSet, type CardioTarget } from './cardioSet';
import { workoutFacts } from './WorkoutStats';

const { activities } = TEST_CATALOGUE;
const run = activities.find(({ id }) => id === 'run') as CardioActivity;

const logged = (id: string, set_index: number, over: object = {}): LoggedSet =>
  ({
    ...{ id, set_index, type: 'working', seconds: 60, meters: 250, cardio: null },
    ...{ workout_exercise_id: 'row' },
    ...over,
  }) as unknown as LoggedSet;

const part = (kind: string, seconds: number, block?: number) => ({
  ...{ seconds, cardio: { kind, ...(block !== undefined && { block }) } },
});

/** A warm-up, two rounds and a cool-down; the second round was not run. */
const workout = (sets: LoggedSet[], over: object = {}): Workout =>
  ({
    id: 'w',
    plan: {
      id: 'w',
      slots: [
        {
          ...{ id: 'slot', exercise: 'lib.0685', input: 'distance' },
          warmups: [part('warmup', 300)],
          sets: [part('work', 60, 1), part('recovery', 60, 1), part('work', 60, 1)],
          intensity: [],
        },
      ],
    },
    exercises: [{ id: 'row', exercise_id: 'lib.0685', slot_id: 'slot', position: 0, sets }],
    totals: {
      ...{ duration_seconds: 1500, work_sets: 3, volume: 0 },
      ...{ cardio_meters: 5000, cardio_heart_rate: 151 },
    },
    ...over,
  }) as unknown as Workout;

describe('a logged session beside its plan', () => {
  it('names the parts and says which were not run', () => {
    const sets = [
      logged('a', 0, { type: 'warmup' }),
      logged('b', 0),
      logged('c', 1),
      logged('extra', 7),
    ];
    const done = workout(sets);
    const phases = phasesOf(done, done.exercises[0]!)!;
    expect(phases.map(({ name, logged: set }) => [name, set?.id ?? null])).toEqual([
      ['Warm-up', 'a'],
      ['Work 1/2', 'b'],
      ['Rest 1/2', 'c'],
      ['Work 2/2', null],
    ]);
    expect(extraSets(done.exercises[0]!, phases).map(({ id }) => id)).toEqual(['extra']);
  });

  it('has no parts without a planned session', () => {
    const free = workout([logged('a', 0)], { plan: null });
    expect(phasesOf(free, free.exercises[0]!)).toBeNull();
  });

  it('is cardio by the exercise, by how it is logged or by its details', () => {
    const row = (exercise_id: string, sets: LoggedSet[] = []) => ({ exercise_id, sets });
    expect(activityOf(row('lib.0685'), activities, null)?.id).toBe('run');
    expect(activityOf(row('own'), activities, 'distance')).toMatchObject({ has_distance: true });
    expect(activityOf(row('own', [logged('a', 0, { cardio: { hr: 1 } })]), activities, null)?.id) //
      .toBe('other');
    expect(activityOf(row('own', [logged('a', 0)]), activities, 'reps')?.id).toBe('other');
    expect(activityOf(row('bench'), activities, 'reps')).toBeNull();
  });

  it('is a session when every exercise with sets was cardio', () => {
    const plain = logged('l', 0, { meters: null });
    const far = logged('a', 0);
    const of = (...rows: [string, LoggedSet[]][]) =>
      ({ exercises: rows.map(([exercise_id, sets]) => ({ exercise_id, sets })) }) as Workout;
    const activityFor: ActivityFor = (each) =>
      activityOf(each, activities, each.exercise_id === 'ride' ? 'distance' : 'reps');
    expect(isCardioOnly(of(['ride', [plain]], ['bench', []]), activityFor)).toBe(true);
    expect(isCardioOnly(of(['own', [far]], ['bench', [plain]]), activityFor)).toBe(false);
    expect(isCardioOnly(of(['bench', []]), activityFor)).toBe(false);
    // While the catalogue still loads, a distance is enough.
    expect(isCardioOnly(of(['own', [far]]), () => null)).toBe(true);
  });
});

describe('what a workout amounts to', () => {
  const units = { weightUnit: 'kg', distanceUnit: 'km' } as const;
  const labels = (done: Workout, isCardio: boolean) =>
    workoutFacts(done, () => (isCardio ? run : null), units).map(({ label }) => label);

  it('leaves out sets and volume for cardio alone', () => {
    const done = workout([logged('b', 0)]);
    expect(labels(done, true)).toEqual(['Duration', 'Distance', 'Avg heart rate', 'Rounds']);
    const lifted = workout([logged('b', 0, { meters: null })]);
    expect(labels(lifted, false)).toEqual(['Duration', 'Sets', 'Volume', 'Distance']);
    expect(workoutFacts(done, () => run, units).at(-1)?.value).toBe('1 of 2');
  });
});

describe('changing a segment', () => {
  const edit = (over: object = {}): CardioTarget => ({
    ...{ mode: 'edit', activity: run, exerciseName: 'Run' },
    set: logged('b', 0, { seconds: 61.4, meters: 1234.5, cardio: { hr: 150 }, ...over }),
  });

  it('keeps the seconds and metres it was logged with when they were not touched', () => {
    const target = edit();
    const form = cardioSetForm(target, 'mi');
    expect(cardioSetWrite(target, form, 'mi')).toEqual({
      fields: { seconds: 61.4, meters: 1234.5 },
      details: { hr: 150 },
    });
    expect(cardioSetWrite(target, { ...form, details: { hr: '' } }, 'mi')).toMatchObject({
      details: { hr: null },
    });
    expect(cardioSetWrite(target, { ...form, time: '' }, 'mi')).toHaveProperty('error');
  });

  it('sends the set and then its details', async () => {
    const api = {
      patch: vi.fn(() => Promise.resolve({})),
      post: vi.fn(() => Promise.resolve({ id: 'new', workout_exercise_id: 'row' })),
    };
    const send = (target: CardioTarget, details: Record<string, unknown>) =>
      saveCardioSet(api as unknown as Parameters<typeof saveCardioSet>[0], 'w', target, {
        ...{ fields: { seconds: 60, meters: null }, details },
      });
    await send(edit(), { hr: 155 });
    expect(api.patch.mock.calls).toEqual([
      ['/v1/sets/b', { seconds: 60, meters: null }],
      ['/v1/workout-exercises/row/cardio', { set_id: 'b', details: { hr: 155 } }],
    ]);
    api.patch.mockClear();
    const shared = { activity: run, exerciseName: 'Run' };
    await send({ ...shared, mode: 'new', exerciseId: 'lib.0685', workoutExerciseId: 'row' }, {});
    expect(api.post.mock.calls).toEqual([
      [
        '/v1/workouts/w/sets',
        {
          ...{ exercise_id: 'lib.0685', type: 'working', seconds: 60, meters: null },
          workout_exercise_id: 'row',
        },
      ],
    ]);
    expect(api.patch).not.toHaveBeenCalled();
    await send({ ...shared, mode: 'session', workoutExerciseId: 'row' }, { kcal: 400 });
    expect(api.patch.mock.calls).toEqual([
      ['/v1/workout-exercises/row/cardio', { details: { kcal: 400 } }],
    ]);
  });
});
