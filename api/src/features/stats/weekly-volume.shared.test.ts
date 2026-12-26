import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { SetFacts } from '../../engine/stats/sets.js';
import { weeklyVolume, type TrainedExercise } from '../../engine/stats/weekly-volume.js';

/**
 * The cases the app's muscle volume test reads too (`fixtures/weekly-muscle-volume.json`): the
 * API's weekly volume must give the app's numbers.
 */
interface SharedSet {
  type: string;
  weight?: number;
  weightText?: string;
  reps?: number;
  seconds?: number;
  meters?: number;
}

interface SharedCases {
  exercises: Record<string, { primaryMuscles: string[]; secondaryMuscles: string[] }>;
  cases: {
    name: string;
    workouts: { startedAt: string; exercises: { exerciseId: string; sets: SharedSet[] }[] }[];
    weeks: { weekStart: string; workSets: number; muscles: Record<string, number> }[];
  }[];
}

const shared = JSON.parse(
  readFileSync(new URL('../../../../fixtures/weekly-muscle-volume.json', import.meta.url), 'utf8'),
) as SharedCases;

const factsOf = (set: SharedSet): SetFacts => ({
  type: set.type,
  weight: set.weight ?? null,
  weightText: set.weightText ?? null,
  reps: set.reps ?? null,
  seconds: set.seconds ?? null,
  meters: set.meters ?? null,
});

function trainedOf(workouts: SharedCases['cases'][number]['workouts']): TrainedExercise[] {
  return workouts.flatMap((workout) =>
    workout.exercises.map((exercise) => ({
      startedAt: workout.startedAt,
      primaryMuscles: shared.exercises[exercise.exerciseId]?.primaryMuscles ?? [],
      secondaryMuscles: shared.exercises[exercise.exerciseId]?.secondaryMuscles ?? [],
      sets: exercise.sets.map(factsOf),
    })),
  );
}

describe('weekly volume on the shared cases', () => {
  it.each(shared.cases)('$name', ({ workouts, weeks }) => {
    const answer = weeklyVolume(trainedOf(workouts)).map((week) => ({
      weekStart: week.weekStart,
      workSets: week.workSets,
      muscles: Object.fromEntries(week.muscles.map((entry) => [entry.muscle, entry.sets])),
    }));
    expect(answer).toEqual(weeks);
  });
});
