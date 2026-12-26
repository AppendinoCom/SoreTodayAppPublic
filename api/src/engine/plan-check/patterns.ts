/** The basic movements a plan covers (`app/lib/domain/analysis/movement_pattern.dart`). */

export const MOVEMENT_PATTERNS = [
  'squat',
  'hinge',
  'horizontalPush',
  'verticalPush',
  'horizontalPull',
  'verticalPull',
] as const;
export type MovementPattern = (typeof MOVEMENT_PATTERNS)[number];

/** By the family of an exercise (`engine/library/movement.ts`); an accessory has none. */
const PATTERN_OF: Readonly<Record<string, MovementPattern>> = {
  squat: 'squat',
  lunge: 'squat',
  hinge: 'hinge',
  bridge: 'hinge',
  horizontalPress: 'horizontalPush',
  dip: 'horizontalPush',
  overheadPress: 'verticalPush',
  row: 'horizontalPull',
  pullUp: 'verticalPull',
  pulldown: 'verticalPull',
};
export const patternOf = (family: string): MovementPattern | null => PATTERN_OF[family] ?? null;

export const BALANCE_SIDES = ['push', 'pull', 'quad', 'hinge'] as const;
export type BalanceSide = (typeof BALANCE_SIDES)[number];
export type SideOf = (family: string) => BalanceSide | null;

const sides =
  (of: Readonly<Record<string, BalanceSide>>): SideOf =>
  (family) =>
    of[family] ?? null;

/** Arm work is left out: curls and pushdowns balance each other. */
export const pushPullSideOf = sides({
  horizontalPress: 'push',
  overheadPress: 'push',
  dip: 'push',
  fly: 'push',
  row: 'pull',
  pullUp: 'pull',
  pulldown: 'pull',
  pullover: 'pull',
  rearFly: 'pull',
});

export const quadHingeSideOf = sides({
  squat: 'quad',
  lunge: 'quad',
  legExtension: 'quad',
  hinge: 'hinge',
  bridge: 'hinge',
  legCurl: 'hinge',
});

/** The main lifts a strength plan is graded on. */
export const KEY_LIFTS = ['squat', 'benchPress', 'deadlift', 'overheadPress'] as const;
export type KeyLift = (typeof KEY_LIFTS)[number];

/** The family that stands for each. */
export const FAMILY_OF_LIFT: Readonly<Record<KeyLift, string>> = {
  squat: 'squat',
  benchPress: 'horizontalPress',
  deadlift: 'hinge',
  overheadPress: 'overheadPress',
};
