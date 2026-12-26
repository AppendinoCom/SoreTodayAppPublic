import { groupBy, sumBy } from '../stats/log.js';
import { atLeast, finding, orOnTarget, type Finding, type FixHint } from './finding.js';
import { FAMILY_OF_LIFT, KEY_LIFTS, type KeyLift } from './patterns.js';
import { planStandardFor, type CheckSettings } from './standards.js';
import { causeOf, slotsOfWeek, type SlotTally, type WeekTally } from './tally.js';

/** How a strength plan trains its main lifts (`app/lib/domain/analysis/key_lift_check.dart`). */

const setsOf = (slots: readonly SlotTally[]): number => sumBy(slots, (slot) => slot.workSets);

/** The slots of a lift's main exercise: the one of its family with the most sets. */
function mainExercise(tally: WeekTally, lift: KeyLift): SlotTally[] {
  const slots = slotsOfWeek(tally).filter(
    ({ family, workSets }) => family === FAMILY_OF_LIFT[lift] && workSets > 0,
  );
  const byExercise = [...groupBy(slots, (slot) => slot.exerciseId).values()];
  return byExercise.reduce<SlotTally[]>(
    (main, each) => (setsOf(each) > setsOf(main) ? each : main),
    [],
  );
}

/** So that a cycle of an odd length is not a hair short. */
const HAIR = 0.05;

function liftFinding(
  tally: WeekTally,
  lift: KeyLift,
  wanted: { sets: number; days: number },
): Finding[] {
  const slots = mainExercise(tally, lift);
  const said = { kind: 'keyLift', lift, target: atLeast(wanted.sets) } as const;
  const [main] = slots;
  if (main === undefined) {
    const missing = { status: 'holdingBack', deviation: 'missing' } as const;
    return [finding({ ...said, ...missing, fix: { kind: 'addKeyLift', lift } })];
  }
  const { exerciseId } = main;
  const sets = setsOf(slots) * tally.perWeek;
  const days = new Set(slots.map((slot) => slot.dayId)).size * tally.perWeek;
  const hasFewSets = sets + HAIR < wanted.sets;
  if (!hasFewSets && days + HAIR >= wanted.days) return [];
  const fix: FixHint = hasFewSets
    ? { kind: 'addKeyLiftSets', lift, exerciseId, sets: Math.ceil(wanted.sets) }
    : { kind: 'addKeyLiftDays', lift, exerciseId, days: wanted.days };
  return [
    finding({
      ...said,
      status: sets < wanted.sets / 2 ? 'holdingBack' : 'worthALook',
      deviation: 'low',
      value: sets,
      secondValue: days,
      causes: slots.map((slot) => causeOf(slot, slot.workSets * tally.perWeek)),
      fix,
    }),
  ];
}

/** Each main lift's direct sets and days; only for a goal that grades them. */
export function keyLiftFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const { keyLifts } = planStandardFor(s);
  if (keyLifts === null) return [];
  return orOnTarget(
    'keyLift',
    KEY_LIFTS.flatMap((lift) => liftFinding(tally, lift, keyLifts)),
    { target: atLeast(keyLifts.sets) },
  );
}
