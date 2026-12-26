import { describe, expect, it } from 'vitest';
import type { LoggedSet, Workout } from '../../api/types';
import { testProgram } from '../../editor/testProgram';
import { effortAsked, plannedSlots } from './workoutPlan';

const set = (id: string, rir: number | null) => ({ id, rir }) as LoggedSet;
const workout = {
  id: 'w',
  plan: {
    id: 'r',
    name: 'Arms',
    slots: [
      { id: 's1', exercise: 'curl', sets: [{ reps: '10', rir: 1 }] },
      { id: 's2', exercise: 'dip', warmups: [{ reps: '5', rir: 4 }], sets: [{ reps: '12' }] },
    ],
  },
  exercises: [
    { id: 'e1', exercise_id: 'curl', slot_id: 's1', sets: [set('a', null)] },
    { id: 'e2', exercise_id: 'dip', slot_id: 's2', sets: [set('b', null), set('c', 2)] },
    { id: 'e3', exercise_id: 'row', slot_id: null, sets: [set('d', null)] },
  ],
} as unknown as Workout;
const slots = plannedSlots(workout, undefined);
const editOf = (of: LoggedSet) => ({ mode: 'edit' as const, set: of, exerciseName: '' });
const newIn = (workoutExerciseId: string | null, slotId?: string) => ({
  ...{ mode: 'new' as const, exerciseId: 'x', workoutExerciseId },
  ...(slotId !== undefined && { slotId }),
});

describe('effort in the form of a set', () => {
  it('is asked for where the plan aims for it, as in the app', () => {
    expect(effortAsked(workout, slots, newIn('e1'), 'rpe')).toBe('rpe');
    expect(effortAsked(workout, slots, newIn(null, 's1'), 'rir')).toBe('rir');
    expect(effortAsked(workout, slots, editOf(set('a', null)), 'rir')).toBe('rir');
    expect(effortAsked(workout, slots, newIn('e2'), 'rir')).toBeNull();
    expect(effortAsked(workout, slots, newIn('e3'), 'rir')).toBeNull();
    expect(effortAsked(workout, slots, newIn(null), 'rir')).toBeNull();
  });

  it('is there for a set that has it, and nowhere when effort is not tracked', () => {
    expect(effortAsked(workout, slots, editOf(set('c', 2)), 'rir')).toBe('rir');
    expect(effortAsked(workout, slots, editOf(set('c', 2)), null)).toBeNull();
    expect(effortAsked(workout, slots, null, 'rir')).toBeNull();
  });

  it('reads the day of a program, in its week', () => {
    const day = { plan: null, week_number: 2, day_id: 'd1' } as unknown as Workout;
    const planned = plannedSlots(day, testProgram());
    expect(planned.map((slot) => slot.id)).toEqual(['a', 'b', 'c']);
    expect(planned[0]?.sets?.[0]?.rir).toBe(3);
    expect(plannedSlots(day, undefined)).toEqual([]);
    expect(plannedSlots({ ...day, day_id: 'gone' }, testProgram())).toEqual([]);
  });
});
