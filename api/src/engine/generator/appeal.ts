import type { ExerciseUse } from './past.js';

/**
 * How much more or less a Smart workout wants an exercise than its plain score says (the app's
 * `exercise_appeal.dart`): what the lifter marked and how much variety they like. A staple scores
 * about 1.5 and a shuffle moves a score by up to 0.3.
 */

export const PREFERENCES = ['favorite', 'less', 'never'] as const;
export type Preference = (typeof PREFERENCES)[number];
export const VARIETIES = ['low', 'medium', 'high'] as const;
export type Variety = (typeof VARIETIES)[number];

/** Each mark is a setting of its own, named by its exercise, so two devices never undo each other. */
export const PREFERENCE_PREFIX = 'exercisePreference.';

const MARKED: Readonly<Record<Preference, number>> = { favorite: 1.2, less: -1, never: 0 };

export interface Taste {
  preferences: ReadonlyMap<string, Preference>;
  variety: Variety;
}

const HOUR = 3_600_000;

/** Whole hours, as the app counts them, in days. */
const daysSince = (at: number, now: number): number => Math.trunc((now - at) / HOUR) / 24;

function appealOfVariety(variety: Variety, known: ExerciseUse | undefined, now: number): number {
  // Something new is welcome to a lifter who likes variety.
  if (known === undefined) return variety === 'high' ? 0.2 : 0;
  const days = daysSince(known.lastAt, now);
  // The same lifts, session after session.
  if (variety === 'low') return 0.4;
  if (variety === 'medium') return days < 4 ? -0.5 * (1 - days / 4) : 0;
  return days < 10 ? -(1 - days / 10) : 0;
}

/** What to add to the score of an exercise. */
export const appealOf =
  ({ preferences, variety }: Taste, use: ReadonlyMap<string, ExerciseUse>, now: number) =>
  (exerciseId: string): number => {
    const mark = preferences.get(exerciseId);
    return (
      (mark === undefined ? 0 : MARKED[mark]) + appealOfVariety(variety, use.get(exerciseId), now)
    );
  };

/** The exercises never to pick. */
export const neverPicked = ({ preferences }: Taste): Set<string> =>
  new Set([...preferences].filter(([, mark]) => mark === 'never').map(([id]) => id));
