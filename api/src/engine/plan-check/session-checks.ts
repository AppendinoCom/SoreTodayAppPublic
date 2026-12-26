import { atMost, finding, mostSetsFirst, orOnTarget, wholeSets, type Finding } from './finding.js';
import { planStandardFor, type CheckSettings } from './standards.js';
import { causeOf, type DayTally, type WeekTally } from './tally.js';

/** How big and how long each session is (`app/lib/domain/analysis/session_checks.dart`). */

/** Past the ceiling by this share a session's sets or minutes hold the plan back. */
const FAR_PAST_SETS = 1.35;
const OVER_TIME = 1.1;
const FAR_OVER_TIME = 1.4;

const causesOfDay = (day: DayTally) =>
  mostSetsFirst(
    day.slots.filter((slot) => slot.workSets > 0).map((slot) => causeOf(slot, slot.workSets)),
  );

const mostOf = (tally: WeekTally, value: (day: DayTally) => number): number =>
  Math.max(0, ...tally.days.map(value));

/** Work sets of each session against what a session holds well. */
export function sessionWorkloadFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const { sessionWorkSets: ceiling } = planStandardFor(s);
  const target = atMost(ceiling);
  const findings = tally.days
    .filter((day) => day.workSets > ceiling)
    .map((day) =>
      finding({
        kind: 'sessionWorkload',
        status: day.workSets > ceiling * FAR_PAST_SETS ? 'holdingBack' : 'worthALook',
        deviation: 'high',
        dayId: day.day.id,
        value: day.workSets,
        target,
        causes: causesOfDay(day),
        fix: { kind: 'trimSets', dayId: day.day.id, sets: wholeSets(day.workSets - ceiling) },
      }),
    );
  const value = mostOf(tally, (day) => day.workSets);
  return orOnTarget('sessionWorkload', findings, { value, target });
}

/** Estimated minutes of each session against the lifter's time; nothing when it is not known. */
export function sessionTimeFindings(tally: WeekTally, s: CheckSettings): Finding[] {
  const budget = s.sessionMinutes;
  if (budget === null) return [];
  const target = atMost(budget);
  const findings = tally.days
    .filter((day) => day.minutes > budget * OVER_TIME)
    .map((day) =>
      finding({
        kind: 'sessionTime',
        status: day.minutes > budget * FAR_OVER_TIME ? 'holdingBack' : 'worthALook',
        deviation: 'high',
        dayId: day.day.id,
        value: day.minutes,
        target,
        causes: causesOfDay(day),
        fix: { kind: 'trimMinutes', dayId: day.day.id, minutes: day.minutes - budget },
      }),
    );
  return orOnTarget('sessionTime', findings, { value: mostOf(tally, (d) => d.minutes), target });
}
