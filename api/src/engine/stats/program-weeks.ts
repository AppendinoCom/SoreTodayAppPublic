import { type LifterCalendar } from '../calendar/lifter-calendar.js';
import { isRecord, type SlotChangeRef } from '../plan/program-day.js';
import { trainingDays } from '../plan/run-position.js';
import { programWeekKind, type WeekKind } from '../plan/week-kind.js';
import { dayOfWorkout, groupBy, type LogWorkout, type ProgramPosition } from './log.js';

/** The weeks of the programs in the log: what each asked for and what became of it. */

export interface ProgramWeek {
  programId: string;
  programName: string;
  cycle: number;
  weekNumber: number;
  kind: WeekKind;
  /** The day its first workout was done, or for a week skipped whole the next week's. */
  startedOn: string;
  /** Training days due: all of a week that is behind, of the last one those done or skipped. */
  planned: number;
  done: number;
  skipped: number;
  /** Nothing of the cycle was trained after it, so its open days may still come. */
  isLast: boolean;
}

export interface SkippedDay {
  programId: string;
  cycle: number;
  weekNumber: number;
  dayId: string;
}

/** A program with what is known of its run. */
export interface RunProgram {
  id: string;
  name: string;
  document: unknown;
  changes: readonly SlotChangeRef[];
}

type Positioned = LogWorkout & { position: ProgramPosition };

const cycleKey = ({ programId, cycle }: { programId: string; cycle: number }) =>
  `${programId}\u0000${cycle}`;
const dayKey = ({ weekNumber, dayId }: { weekNumber: number; dayId: string }) =>
  `${weekNumber}\u0000${dayId}`;

/** The day each week of a cycle began on; a week never trained takes the next one's. */
function startsOf(
  workouts: readonly Positioned[],
  last: number,
  calendar: LifterCalendar,
): Map<number, string> {
  const starts = new Map<number, string>();
  for (const workout of workouts) {
    const day = dayOfWorkout(workout, calendar);
    const known = starts.get(workout.position.weekNumber);
    if (known === undefined || day < known) starts.set(workout.position.weekNumber, day);
  }
  for (let week = last; week >= 1; week -= 1) {
    const next = starts.get(week + 1);
    if (!starts.has(week) && next !== undefined) starts.set(week, next);
  }
  return starts;
}

function weeksOfCycle(
  workouts: readonly Positioned[],
  program: RunProgram,
  skips: ReadonlySet<string>,
  calendar: LifterCalendar,
): ProgramWeek[] {
  const first = workouts[0];
  if (first === undefined || !isRecord(program.document)) return [];
  const { programId, cycle } = first.position;
  const finished = new Set(
    workouts.filter((w) => w.completedAt !== null).map((w) => dayKey(w.position)),
  );
  const last = Math.max(...workouts.map((w) => w.position.weekNumber));
  const starts = startsOf(workouts, last, calendar);
  const byWeek = groupBy(
    trainingDays(program.document, program.changes, cycle),
    (day) => day.weekNumber,
  );
  return [...byWeek].flatMap(([weekNumber, days]) => {
    const startedOn = starts.get(weekNumber);
    if (weekNumber > last || startedOn === undefined) return [];
    const done = days.filter((day) => finished.has(dayKey(day))).length;
    const skipped = days.filter((day) => !finished.has(dayKey(day)) && skips.has(dayKey(day)));
    const isLast = weekNumber === last;
    return [
      {
        programId,
        programName: program.name,
        cycle,
        weekNumber,
        kind: programWeekKind(program.document, weekNumber),
        startedOn,
        planned: isLast ? done + skipped.length : days.length,
        done,
        skipped: skipped.length,
        isLast,
      },
    ];
  });
}

/**
 * The weeks of every program cycle in the log up to the last one trained, by the day they began.
 * Workouts of programs no longer there say nothing of what was planned and are left out.
 */
export function programWeeks(
  workouts: readonly LogWorkout[],
  programs: ReadonlyMap<string, RunProgram>,
  skipped: readonly SkippedDay[],
  calendar: LifterCalendar,
): ProgramWeek[] {
  const positioned = workouts.filter((w): w is Positioned => w.position !== null);
  const skips = groupBy(skipped, cycleKey);
  return [...groupBy(positioned, (workout) => cycleKey(workout.position))]
    .flatMap(([key, own]) => {
      const program = programs.get(own[0]?.position.programId ?? '');
      if (program === undefined) return [];
      return weeksOfCycle(own, program, new Set((skips.get(key) ?? []).map(dayKey)), calendar);
    })
    .sort((a, b) => (a.startedOn < b.startedOn ? -1 : a.startedOn > b.startedOn ? 1 : 0));
}
