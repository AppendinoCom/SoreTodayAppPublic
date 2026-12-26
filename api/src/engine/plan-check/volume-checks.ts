import { MAJOR_MUSCLES } from '../stats/muscle-load.js';
import {
  atLeast,
  atMost,
  finding,
  orOnTarget,
  wholeSets,
  type Band,
  type Finding,
} from './finding.js';
import { isLighterWeek } from './check-week.js';
import {
  capForGoal,
  GRADED_MUSCLES,
  planStandardFor,
  SLOW_MUSCLES,
  weeklyBandOf,
  type CheckSettings,
} from './standards.js';
import {
  causesOf,
  causesOnDays,
  setsOnDay,
  weeklySets,
  type DayTally,
  type WeekTally,
} from './tally.js';

/** Sets per muscle in a week and in a session (`app/lib/domain/analysis/volume_checks.dart`). */

/** Past this many times the top of the range a muscle's weekly sets hold the plan back. */
const FAR_ABOVE_SHARE = 1.5;

const isBelow = ({ min }: Band, value: number): boolean => min !== null && value < min;
const isAbove = ({ max }: Band, value: number): boolean => max !== null && value > max;

function volumeFinding(muscle: string, tally: WeekTally, s: CheckSettings): Finding[] {
  const standard = planStandardFor(s);
  const value = weeklySets(tally, muscle);
  const target = weeklyBandOf(muscle, s);
  const graded = (isFar: boolean, said: Pick<Finding, 'deviation' | 'fix'>) => [
    finding({
      kind: 'muscleVolume',
      status: capForGoal(isFar ? 'holdingBack' : 'worthALook', standard),
      ...{ muscle, value, target },
      causes: causesOf(tally, muscle),
      ...said,
    }),
  ];
  if (isBelow(target, value) && !isLighterWeek(tally.week)) {
    const isFar = MAJOR_MUSCLES.includes(muscle) && value < standard.holdsBackBelow;
    const sets = wholeSets((target.min ?? 0) - value);
    return graded(isFar, {
      deviation: value === 0 ? 'missing' : 'low',
      fix: { kind: 'addMuscleSets', muscle, sets },
    });
  }
  if (!isAbove(target, value)) return [];
  const max = target.max ?? 0;
  return graded(value > max * FAR_ABOVE_SHARE, {
    deviation: 'high',
    fix: { kind: 'removeMuscleSets', muscle, sets: wholeSets(value - max) },
  });
}

/**
 * Weekly sets of every graded muscle against its range. In an intro or a deload week less is the
 * point, so only too much is graded.
 */
export const muscleVolumeFindings = (tally: WeekTally, s: CheckSettings): Finding[] =>
  orOnTarget(
    'muscleVolume',
    GRADED_MUSCLES.flatMap((muscle) => volumeFinding(muscle, tally, s)),
  );

/** Sets of a muscle that make a day count as training it. */
const TRAINING_DAY_SETS = 1;
/** So that a cycle of an odd length is not a hair short. */
const HAIR = 0.05;

/** On how many days a week each big muscle is trained; one with no sets is for its volume. */
export function muscleFrequencyFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const { minDaysPerMuscle: days } = planStandardFor(s);
  const target = atLeast(days);
  const findings = MAJOR_MUSCLES.flatMap((muscle) => {
    if (weeklySets(tally, muscle) <= 0) return [];
    const trained = tally.days.filter((day) => setsOnDay(day, muscle) >= TRAINING_DAY_SETS);
    const value = trained.length * tally.perWeek;
    if (value + HAIR >= days) return [];
    return [
      finding({
        kind: 'muscleFrequency',
        status: 'worthALook',
        deviation: 'low',
        ...{ muscle, value, target },
        causes: causesOf(tally, muscle),
        fix: { kind: 'spreadMuscle', muscle, days },
      }),
    ];
  });
  return orOnTarget('muscleFrequency', findings, { target });
}

/** Sets past the cap of a session by this much hold a plan back. */
const FAR_PAST_CAP = 5;

/** Sets of each graded muscle in each session against where more of them add little. */
export function sessionMuscleFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const { sessionMuscleCap: cap } = planStandardFor(s);
  const target = atMost(cap);
  const sets = tally.days.flatMap((day) =>
    GRADED_MUSCLES.map((muscle) => ({ day: day.day.id, muscle, value: setsOnDay(day, muscle) })),
  );
  const findings = sets
    .filter(({ value }) => value > cap)
    .map(({ day: dayId, muscle, value }) =>
      finding({
        kind: 'sessionMuscleSets',
        status: value > cap + FAR_PAST_CAP ? 'holdingBack' : 'worthALook',
        deviation: 'high',
        ...{ muscle, dayId, value, target },
        causes: causesOnDays(tally, muscle, [dayId]),
        fix: { kind: 'moveSetsToAnotherDay', muscle, dayId, sets: wholeSets(value - cap) },
      }),
    );
  const value = Math.max(0, ...sets.map((each) => each.value));
  return orOnTarget('sessionMuscleSets', findings, { value, target });
}

/** Sets of a slow muscle on each of two days in a row worth a look, and those that hold back. */
const HARD_DAY_SETS = 4;
const VERY_HARD_DAY_SETS = 8;

/** Training days on consecutive calendar days, the last of the week followed by the first. */
function daysInARow({ days, week }: WeekTally): [DayTally, DayTally][] {
  if (days.length < 2) return [];
  return days.flatMap((day, index) => {
    const next = days[(index + 1) % days.length];
    if (next === undefined) return [];
    const apart = (next.day.position - day.day.position + week.spanDays) % week.spanDays;
    return apart === 1 ? [[day, next] satisfies [DayTally, DayTally]] : [];
  });
}

/** The slow muscle hit hardest on both days, with the sets of the easier one. */
function hardestOnBoth(first: DayTally, next: DayTally): { muscle: string; low: number } | null {
  return SLOW_MUSCLES.reduce<{ muscle: string; low: number } | null>((worst, muscle) => {
    const low = Math.min(setsOnDay(first, muscle), setsOnDay(next, muscle));
    return low >= HARD_DAY_SETS && low > (worst?.low ?? 0) ? { muscle, low } : worst;
  }, null);
}

/** A slow muscle trained hard on two days in a row, at most one finding per pair of days. */
export function backToBackFindings(tally: WeekTally): Finding[] {
  const findings = daysInARow(tally).flatMap(([first, next]) => {
    const worst = hardestOnBoth(first, next);
    if (worst === null) return [];
    const { muscle, low } = worst;
    const [dayId, otherDayId] = [first.day.id, next.day.id];
    return [
      finding({
        kind: 'backToBack',
        status: low >= VERY_HARD_DAY_SETS ? 'holdingBack' : 'worthALook',
        deviation: 'high',
        ...{ muscle, dayId, otherDayId, target: atMost(HARD_DAY_SETS) },
        value: setsOnDay(first, muscle),
        secondValue: setsOnDay(next, muscle),
        causes: causesOnDays(tally, muscle, [dayId, otherDayId]),
        fix: { kind: 'spaceDaysApart', muscle, firstDayId: dayId, nextDayId: otherDayId },
      }),
    ];
  });
  return orOnTarget('backToBack', findings);
}
