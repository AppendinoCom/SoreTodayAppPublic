import { beforeAll, describe, expect, it } from 'vitest';
import type { LiftExercise } from '../engine/generator/lift-exercise.js';
import { loadExerciseLibrary } from '../library/exercise-library.js';
import {
  adaptedDayOf,
  catalogueOf,
  shared,
  smartLinesOf,
  smartWorkoutOf,
  type SmartCase,
} from './shared-smart.js';

/** The cases the app is held to too (`app/test/domain/generator/smart_workout_shared_test.dart`). */

let exercises: Map<string, LiftExercise>;
beforeAll(async () => {
  exercises = catalogueOf(await loadExerciseLibrary());
});

const named = <T extends { name: string }>(cases: readonly T[]) =>
  cases.map((each) => [each.name, each] as const);

describe('a Smart workout as the app proposes it', () => {
  it.each(named<SmartCase>(shared.cases))('%s', (_name, json) => {
    expect(smartWorkoutOf(json, exercises)).toEqual(json.expected);
  });
});

describe('many wishes, the exercises, sets and weights of the app', () => {
  it.each(named<SmartCase>(shared.sweep))('%s', (_name, json) => {
    expect(smartLinesOf(json, exercises)).toEqual(json.expected);
  });
});

describe('a program day at a gym that cannot do all of it', () => {
  it.each(named(shared.adapted))('%s', (_name, json) => {
    expect(adaptedDayOf(json, exercises)).toEqual(json.expected);
  });
});
