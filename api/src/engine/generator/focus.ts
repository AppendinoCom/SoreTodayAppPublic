import { isCompoundFamily } from '../library/movement.js';
import type { FreshnessOf } from '../stats/recovery.js';
import type { Focus } from '../week-planner/item.js';

/** What a workout is about and which lifts that asks for (the app's `workout_focus.dart`). */

/** One exercise a focus asks for: a muscle and the kind of movement. */
export interface FocusNeed {
  /** The muscles that would do, the preferred one first; the freshest is trained. */
  muscles: readonly [string, ...string[]];
  /** The movement families that would do; with none, any. */
  families: readonly string[];
}

export const isCompoundNeed = ({ families }: FocusNeed): boolean => families.some(isCompoundFamily);

const need = (muscles: string | readonly [string, ...string[]], ...families: string[]) => ({
  muscles: typeof muscles === 'string' ? ([muscles] as const) : muscles,
  families,
});

const VERTICAL = ['pullUp', 'pulldown'];

/**
 * Asked for twice on their day, as one and the same need: once tried, the second one counts as
 * tried too and waits behind the needs nothing was found for yet.
 */
const CHEST_PRESS = need('Chest', 'horizontalPress');
const BICEPS_CURL = need('Biceps', 'curl');

/** What each focus asks for, the most important first: a short workout trains only the first few. */
export const FOCUS_NEEDS: Readonly<Record<Focus, readonly FocusNeed[]>> = {
  fullBody: [
    need('Quads', 'squat'),
    need('Chest', 'horizontalPress'),
    need(['Lats', 'Mid Back'], ...VERTICAL, 'row'),
    need(['Hamstrings', 'Glutes'], 'hinge'),
    need('Shoulders', 'overheadPress'),
    need('Abs', 'core'),
    need('Biceps', 'curl'),
    need('Triceps', 'tricepsExtension'),
    need('Calves', 'calfRaise'),
  ],
  upper: [
    need('Chest', 'horizontalPress'),
    need('Lats', ...VERTICAL),
    need('Shoulders', 'overheadPress'),
    need('Mid Back', 'row'),
    need('Biceps', 'curl'),
    need('Triceps', 'tricepsExtension'),
    need('Side Delts', 'lateralRaise'),
    need('Rear Delts', 'rearFly'),
    need('Chest', 'fly'),
  ],
  lower: [
    need('Quads', 'squat'),
    need(['Hamstrings', 'Glutes'], 'hinge'),
    need('Quads', 'lunge', 'squat'),
    need('Hamstrings', 'legCurl'),
    need('Calves', 'calfRaise'),
    need('Abs', 'core'),
    need('Glutes', 'bridge', 'hinge'),
    need('Quads', 'legExtension'),
    need(['Obliques', 'Lower Back']),
  ],
  push: [
    CHEST_PRESS,
    need('Shoulders', 'overheadPress'),
    need('Triceps', 'tricepsExtension'),
    need('Side Delts', 'lateralRaise'),
    need('Chest', 'fly', 'dip'),
    need('Triceps', 'dip', 'horizontalPress', 'tricepsExtension'),
    CHEST_PRESS,
    need('Front Delts', 'frontRaise'),
  ],
  pull: [
    need('Lats', ...VERTICAL),
    need('Mid Back', 'row'),
    BICEPS_CURL,
    need('Rear Delts', 'rearFly'),
    need(['Lats', 'Mid Back'], 'row', ...VERTICAL, 'pullover'),
    need('Traps', 'shrug'),
    BICEPS_CURL,
    need('Forearms', 'forearm'),
  ],
  legs: [
    need('Quads', 'squat'),
    need(['Hamstrings', 'Glutes'], 'hinge'),
    need('Quads', 'lunge', 'squat'),
    need('Hamstrings', 'legCurl'),
    need('Calves', 'calfRaise'),
    need('Quads', 'legExtension'),
    need('Glutes', 'bridge', 'hinge'),
    need(['Adductors', 'Abductors'], 'hipIsolation'),
  ],
};

/** How many of a focus's needs count when it is judged. */
export const JUDGED_NEEDS = 5;

export const freshestOf = (muscles: readonly string[], freshnessOf: FreshnessOf): number =>
  Math.max(...muscles.map(freshnessOf));

/** How fresh the muscles of a focus are: the mean over its first needs, the earlier weighing more. */
export function focusFreshness(focus: Focus, freshnessOf: FreshnessOf): number {
  const needs = FOCUS_NEEDS[focus].slice(0, JUDGED_NEEDS);
  let sum = 0;
  let weights = 0;
  needs.forEach(({ muscles }, index) => {
    const weight = needs.length - index;
    sum += weight * freshestOf(muscles, freshnessOf);
    weights += weight;
  });
  return sum / weights;
}
