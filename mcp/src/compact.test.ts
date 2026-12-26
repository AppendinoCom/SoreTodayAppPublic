import { describe, expect, it } from 'vitest';
import { workoutDetail, workoutSummary, type ApiWorkout } from './compact.js';

const workout = (completedAt?: string | null): ApiWorkout =>
  ({
    id: 'w',
    name: null,
    started_at: '2026-12-09T10:00:00.000000Z',
    completed_at: '2026-12-09T11:00:00.000000Z',
    program_id: null,
    cycle: null,
    week_number: null,
    day_id: null,
    routine_id: null,
    exercises: [
      {
        id: 'we',
        exercise_id: 'squat',
        slot_id: 's1',
        skipped: false,
        ...(completedAt === undefined ? {} : { completed_at: completedAt }),
        sets: [],
      },
    ],
  }) satisfies ApiWorkout;

describe('a workout as the MCP shows it', () => {
  it('says when an exercise was completed early', () => {
    const detail = workoutDetail(workout('2026-12-09T10:20:00.000000Z'));
    expect(detail.exercises?.[0]).toMatchObject({
      completed_early_at: '2026-12-09T10:20:00.000000Z',
    });
  });

  it('leaves it out otherwise, and for an older API', () => {
    for (const exercise of [workout(null), workout()].map((w) => workoutDetail(w).exercises?.[0])) {
      expect(exercise).not.toHaveProperty('completed_early_at');
    }
  });

  it('names the sets taken out of the workout', () => {
    const base = workout();
    const exercise = { ...base.exercises[0]!, removed_sets: { working: [1] } };
    const detail = workoutDetail({ ...base, exercises: [exercise] });
    expect(detail.exercises?.[0]).toMatchObject({ removed_sets: { working: [1] } });
    expect(workoutDetail(base).exercises?.[0]).not.toHaveProperty('removed_sets');
  });

  it('says which health store an imported workout came from', () => {
    const imported = { ...workout(), imported_from: 'apple_health' };
    expect(workoutDetail(imported)).toMatchObject({ imported_from: 'apple_health' });
    expect(workoutSummary(imported)).toMatchObject({ imported_from: 'apple_health' });
    for (const logged of [workout(), { ...workout(), imported_from: null }]) {
      expect(workoutDetail(logged)).not.toHaveProperty('imported_from');
    }
  });
});
