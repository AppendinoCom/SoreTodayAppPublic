import { groupBy, sumBy, type InfoOf, type LogWorkout } from './log.js';
import type { PlanWeekVolume } from './plan-volume.js';
import { isWithin, type DaySpan } from './period.js';
import type { ProgramWeek } from './program-weeks.js';
import { creditedSets } from './credited-sets.js';

/** What a program asks for each muscle against what the lifter did of it. */

export interface PlannedMuscle {
  muscle: string;
  planned: number;
  done: number;
}

export interface PlanComparison {
  /** Program weeks compared. */
  weeks: number;
  /** Sets a program week, planned and done in the workouts of those weeks. */
  muscles: PlannedMuscle[];
}

/** The planned volume of each week of a program, by the program's id. */
export type PlanVolumes = ReadonlyMap<string, readonly PlanWeekVolume[]>;

type WeekRef = Pick<ProgramWeek, 'programId' | 'cycle' | 'weekNumber'>;

const keyOf = ({ programId, cycle, weekNumber }: WeekRef) =>
  `${programId}\u0000${cycle}\u0000${weekNumber}`;

function compare(
  weeks: readonly WeekRef[],
  volumes: PlanVolumes,
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
): PlannedMuscle[] {
  const keys = new Set(weeks.map(keyOf));
  const planned = weeks.flatMap(
    (week) => volumes.get(week.programId)?.[week.weekNumber - 1]?.muscles ?? [],
  );
  const own = workouts.filter(({ position }) => position !== null && keys.has(keyOf(position)));
  const done = creditedSets(own, infoOf);
  const byMuscle = groupBy(planned, (entry) => entry.muscle);
  return [...new Set([...byMuscle.keys(), ...done.keys()])]
    .map((muscle) => ({
      muscle,
      planned: sumBy(byMuscle.get(muscle) ?? [], (entry) => entry.sets) / weeks.length,
      done: (done.get(muscle) ?? 0) / weeks.length,
    }))
    .sort((a, b) => b.planned - a.planned || (a.muscle < b.muscle ? -1 : 1));
}

/**
 * The program weeks begun in `span` that are behind the lifter: sets a week each asked for and
 * what their workouts gave. Null without any. The last week of a cycle may go on and is left out.
 */
export function planComparison(
  weeks: readonly ProgramWeek[],
  volumes: PlanVolumes,
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
  span: DaySpan,
): PlanComparison | null {
  const behind = weeks.filter((week) => !week.isLast && isWithin(week.startedOn, span));
  if (behind.length === 0) return null;
  return { weeks: behind.length, muscles: compare(behind, volumes, workouts, infoOf) };
}

/** The week the active run is in: what it asks for and what is done of it so far. */
export function runningWeek(
  week: WeekRef,
  volumes: PlanVolumes,
  workouts: readonly LogWorkout[],
  infoOf: InfoOf,
): PlannedMuscle[] {
  return compare([week], volumes, workouts, infoOf);
}
