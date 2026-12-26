import { describe, expect, it } from 'vitest';
import { hardPace, paceFor } from '../cardio/paces.js';
import type { PlanItem } from '../week-planner/item.js';
import { aheadOf, beforeRace, NOTHING_AHEAD } from './ahead.js';
import { DartRandom } from './dart-random.js';
import { FOCUS_NEEDS } from './focus.js';
import { lighterSetCounts, startedLighter, type SmartReadiness } from './readiness.js';
import { tidySupersets, withExercise, withoutFields, type Slot } from './slots.js';
import { prescriptionFor } from './prescription.js';
import type { LiftExercise } from './lift-exercise.js';

/** What the shared cases of `fixtures/smart-workout.json` do not say on their own. */

const exercise = (id: string): LiftExercise => ({
  ...{ id, name: 'Dumbbell Row', equipment: ['dumbbell'], source: 'library', input_mode: null },
  ...{ primary_muscles: ['Mid Back'], secondary_muscles: [], substitution_ids: [] },
  ...{ is_archived: false, library_id: null },
});

describe('the numbers a seed gives', () => {
  // `Random(seed).nextDouble()` three times over, printed by Dart.
  it.each([
    [0, [0.8255140718871702, 0.8863148172405516, 0.424722653321134]],
    [1, [0.5785012864412081, 0.25563430262583553, 0.9199665121717772]],
    [2026357, [0.24113529407599255, 0.26570777058555795, 0.17487744268211092]],
    [-3, [0.8693459409898953, 0.86926715175531, 0.8890519415920406]],
  ])('are the ones Dart gives for %d', (seed, expected) => {
    const random = new DartRandom(seed);
    expect(expected.map(() => random.nextDouble())).toEqual(expected);
  });
});

describe('the needs of a day', () => {
  it('ask for the same movement twice as one need', () => {
    expect(FOCUS_NEEDS.push[0]).toBe(FOCUS_NEEDS.push[6]);
    expect(FOCUS_NEEDS.pull[2]).toBe(FOCUS_NEEDS.pull[6]);
  });
});

describe('the sets of a lighter day', () => {
  const lift = (own: number, ahead: number, isSmall: boolean) => ({ own, ahead, isSmall });
  it('come off the small lifts first, never under two', () => {
    expect(lighterSetCounts([lift(4, 4, false), lift(3, 3, true), lift(3, 3, true)])).toEqual([
      4, 2, 2,
    ]);
    expect(lighterSetCounts([lift(2, 2, true), lift(2, 2, false)])).toEqual([2, 2]);
  });
  it('are not cut twice for a plan of tomorrow', () => {
    expect(lighterSetCounts([lift(4, 2, false), lift(3, 3, true)])).toEqual([2, 2]);
  });
});

describe('a workout made lighter', () => {
  const slot: Slot = { id: 's1', exercise: 'row', sets: [{ x: 2, reps: '8' }] };
  const readiness: SmartReadiness = {
    adjustment: { level: 'lighter', band: 'low', score: 28 },
    ...{ uncut: new Map([['s1', 3]]), patched: ['s1', 'gone'], blockBefore: null },
  };
  it('starts with its cut sets marked as removed', () => {
    expect(startedLighter([slot], readiness)).toEqual({
      slots: [{ ...slot, sets: [{ x: 3, reps: '8' }] }],
      removed: { s1: [2] },
      mark: { level: 'lighter', band: 'low', score: 28, removed: { s1: [2] }, patched: ['s1'] },
    });
  });
  it('carries no mark on a day as planned', () => {
    const adjustment = { level: 'none', band: 'good', score: 80 } as const;
    expect(startedLighter([slot], { ...readiness, adjustment }).mark).toBeNull();
  });
});

describe('a slot', () => {
  const banded: Slot = {
    ...{ id: 's1', exercise: 'band', sets: [{ x: 3, reps: '8' }], input: 'choice' },
    choices: { source: 'gymBands', band: 'resistance', values: [] },
  };
  it('given another exercise can let go of how the old one picked its load', () => {
    const free = withoutFields(banded, 'input', 'choices');
    const row = withExercise(
      free,
      exercise('row'),
      prescriptionFor('buildMuscle', 'beginner'),
      false,
    );
    expect(row).toMatchObject({ id: 's1', exercise: 'row' });
    expect(row).not.toHaveProperty('choices');
  });
  it('left alone in a superset is in none', () => {
    const paired = { ...banded, superset: 'A', supersetRest: 60 };
    expect(tidySupersets([paired])).toEqual([banded]);
  });
});

describe('what the next days ask of today', () => {
  const race: PlanItem = {
    ...{ id: 'race', day: '2026-12-15', kind: 'cardio', sort_order: 0 },
    document: { fixed: true, activity: { type: 'run', effort: 'hard', importance: 'race' } },
  };
  it('is nothing for a race a week off, but its taper cuts the sets', () => {
    const ahead = aheadOf([race], '2026-12-08');
    expect(ahead).toEqual(NOTHING_AHEAD);
    const tapered = beforeRace(ahead, [race], '2026-12-08');
    expect(tapered.race?.id).toBe('race');
    expect(tapered.taper).toBeLessThan(1);
  });
});

describe('the paces to train at', () => {
  it('are a beginner’s without results, and none on a machine', () => {
    const now = new Date('2026-12-08T17:00:00Z');
    expect(hardPace('run', [], now)).toBe(432);
    expect(hardPace('rowing', [], now)).toBeNull();
  });
  it('are slower for easy work than for intervals', () => {
    expect(paceFor('easy', 300)).toEqual([366, 414]);
    expect(paceFor('interval', 300)).toEqual([282, 300]);
  });
});
