import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { SetFacts } from '../../engine/stats/sets.js';
import {
  recordsByWorkout,
  sessionsByWorkout,
  type RecordSession,
} from '../../engine/stats/records.js';

interface FixtureSet {
  type: string;
  weight?: number;
  reps?: number;
  seconds?: number;
  meters?: number;
}

interface Fixture {
  cases: {
    name: string;
    workouts: {
      id: string;
      startedAt: string;
      exercises: { exerciseId: string; sets: FixtureSet[] }[];
    }[];
    expected: Record<string, Record<string, string[]>>;
  }[];
}

const fixture = JSON.parse(
  readFileSync(new URL('../../../../fixtures/records-by-workout.json', import.meta.url), 'utf8'),
) as Fixture;

const factsOf = (set: FixtureSet): SetFacts => ({
  type: set.type,
  weight: set.weight ?? null,
  weightText: null,
  reps: set.reps ?? null,
  seconds: set.seconds ?? null,
  meters: set.meters ?? null,
});

describe('records by workout, the same cases as the app', () => {
  it.each(fixture.cases)('$name', ({ workouts, expected }) => {
    const logged: RecordSession[] = workouts.flatMap((workout) =>
      workout.exercises.map((exercise) => ({
        workoutId: workout.id,
        startedAt: workout.startedAt,
        exerciseId: exercise.exerciseId,
        sets: exercise.sets.map(factsOf),
      })),
    );
    const found = recordsByWorkout(sessionsByWorkout(logged));
    const shown = Object.fromEntries(
      [...found].map(([workoutId, exercises]) => [
        workoutId,
        Object.fromEntries([...exercises].map(([id, kinds]) => [id, [...kinds].sort()])),
      ]),
    );
    expect(shown).toEqual(expected);
  });
});
