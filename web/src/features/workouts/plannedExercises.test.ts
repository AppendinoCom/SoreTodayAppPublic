import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/workout-slots.json';
import type { LiveExercise, Workout } from '../../api/types';
import { plannedExercises } from './plannedExercises';

/** Rows as `exercise` or `exercise/slot`. */
const workout = (exercises: string[]): Workout =>
  ({
    id: 'w',
    plan: {
      id: 'r',
      name: 'Arms',
      slots: [
        {
          id: 's1',
          exercise: 'curl',
          warmups: [{ reps: '10' }],
          sets: [{ reps: '10-12', rir: 1, x: 3 }],
        },
        { id: 's2', exercise: 'pushdown', sets: [{ reps: '12' }, { reps: '15' }] },
        { id: 's3' },
      ],
    },
    exercises: exercises.map((row, position) => {
      const [exercise = '', slot = null] = row.split('/');
      return { id: `we-${position}`, exercise_id: exercise, slot_id: slot, position };
    }),
  }) as unknown as Workout;

describe('plannedExercises', () => {
  it('lists the plan with its targets until an exercise has a row', () => {
    expect(plannedExercises(workout([]))).toEqual([
      { slotId: 's1', exerciseId: 'curl', target: '1 warm-up · 3 × 10-12 · RIR 1' },
      { slotId: 's2', exerciseId: 'pushdown', target: '2 sets' },
    ]);
    expect(plannedExercises(workout(['curl/s1'])).map((p) => p.exerciseId)).toEqual(['pushdown']);
  });

  it('says a load planned as a percentage', () => {
    const { plan } = workout([]);
    const slots = [{ id: 's1', exercise: 'curl', sets: [{ x: 3, reps: '5', percent: '80' }] }];
    const [planned] = plannedExercises({
      ...workout([]),
      plan: { ...plan, slots },
    } as unknown as Workout);
    expect(planned?.target).toBe('3 × 5 · 80% 1RM');
  });

  it('lists what is left of a program day by its exercises as they stand', () => {
    const ofDay = { ...workout(['curl/s1']), plan: null } as Workout;
    const sheet = [
      { exercise_id: 'curl', slot: { id: 's1', exercise: 'curl' } },
      // Swapped in for this workout, and one added outside the plan.
      { exercise_id: 'dips', slot: { id: 's2', exercise: 'pushdown', sets: [{ reps: '12' }] } },
      { exercise_id: 'plank', slot: null },
    ] as unknown as LiveExercise[];
    expect(plannedExercises(ofDay)).toEqual([]);
    expect(plannedExercises(ofDay, { sheet })).toEqual([
      { slotId: 's2', exerciseId: 'dips', target: '1 × 12' },
    ]);
  });

  it('is empty for a workout without a plan', () => {
    expect(plannedExercises({ id: 'w', plan: null, exercises: [] } as unknown as Workout)).toEqual(
      [],
    );
  });

  /** The cases the app and the API read too. */
  for (const { name, rows, open } of shared.cases) {
    it(name, () => {
      const exercises = rows.map((row) => ({
        exercise_id: row.exercise,
        slot_id: 'slot' in row ? row.slot : null,
      }));
      const planned = plannedExercises({
        id: 'w',
        plan: { id: 'r', name: 'Plan', slots: shared.plan },
        exercises,
      } as unknown as Workout);
      expect(planned.map((slot) => slot.slotId)).toEqual(open);
    });
  }
});
