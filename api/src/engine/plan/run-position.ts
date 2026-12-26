import { localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import {
  programDays,
  resolveRunDay,
  weekCount,
  type JsonRecord,
  type SlotChangeRef,
} from './program-day.js';

/**
 * Where a lifter stands in a program run, as the app's `RunProgress.next` decides it
 * (`app/lib/domain/run/run_progress.dart`): the day they moved "up next" to while that holds,
 * else the day left unfinished last, else the first open training day after the last one trained.
 * Skipped days are stepped over (ADR 0007, `fixtures/program-skip.json`).
 */

export interface RunState {
  programId: string;
  cycle: number;
  /** The "up next" pointer; null follows the log. */
  pointer: { weekNumber: number; dayId: string; setAt: string } | null;
  /** Days skipped, of every cycle; only the run's own cycle counts. */
  skipped?: readonly SkippedRef[];
}

export interface SkippedRef {
  cycle: number;
  weekNumber: number;
  dayId: string;
}

/** Where every day of the cycle stands, as the app's `DayStatus` names it. */
export type DayStatus = 'rest' | 'planned' | 'up_next' | 'in_progress' | 'done' | 'skipped';

export interface RunWorkout {
  id?: string;
  startedAt: string;
  completedAt: string | null;
  programId: string | null;
  cycle: number | null;
  weekNumber: number | null;
  dayId: string | null;
}

/**
 * The day a run begins while that lies after `today`; null once it has begun. A run started for a
 * later day waits like a paused one (`app/lib/domain/run/program_run.dart`, `startsOnOf`).
 */
export function startsOnOf(
  startedAt: string,
  today: string,
  calendar: LifterCalendar,
): string | null {
  const day = localDay(startedAt, calendar);
  return day > today ? day : null;
}

/**
 * Whether a run stands still on `today`: paused, or begun on a day still to come. Nothing is
 * planned from it then (the app's `ProgramRun.isPaused`).
 */
export const runWaits = (
  run: { paused_at: string | null; started_at: string },
  today: string,
  calendar: LifterCalendar,
): boolean => run.paused_at !== null || startsOnOf(run.started_at, today, calendar) !== null;

export interface Position {
  weekNumber: number;
  dayId: string;
}

const same = (a: Position, b: Position) => a.weekNumber === b.weekNumber && a.dayId === b.dayId;

/** Every training day of a cycle in order; rest days (no slots) left out. */
export function trainingDays(
  program: JsonRecord,
  changes: readonly SlotChangeRef[],
  cycle: number,
): Position[] {
  const days: Position[] = [];
  for (let weekNumber = 1; weekNumber <= weekCount(program); weekNumber++) {
    for (const day of programDays(program)) {
      const dayId = String(day['id']);
      const plan = resolveRunDay(program, changes, { cycle, weekNumber, dayId });
      if (plan !== null && plan.slots.length > 0) days.push({ weekNumber, dayId });
    }
  }
  return days;
}

/** A cycle of a run with its workouts: what is finished, skipped and up next. */
export interface RunProgress {
  days: Position[];
  /** This cycle's workouts, oldest first. */
  workouts: RunWorkout[];
  isCompleted(p: Position): boolean;
  isSkipped(p: Position): boolean;
  /** Neither finished nor skipped. */
  isOpen(p: Position): boolean;
  next: Position | null;
  statusOf(p: Position): DayStatus;
}

function followingDay(
  program: JsonRecord,
  days: readonly Position[],
  workouts: readonly RunWorkout[],
  progress: Pick<RunProgress, 'isCompleted' | 'isSkipped' | 'isOpen'>,
): Position | null {
  if (days.length === 0) return null;
  const lastWorkout = workouts.at(-1);
  if (lastWorkout === undefined) return days.find(progress.isOpen) ?? null;
  const last = positionOf(lastWorkout);
  if (!progress.isCompleted(last) && !progress.isSkipped(last)) return last;
  const index = days.findIndex((d) => same(d, last));
  if (index >= 0) return days.slice(index + 1).find(progress.isOpen) ?? null;
  const order = new Map(programDays(program).map((d, i) => [String(d['id']), i]));
  return (
    days.find(
      (d) =>
        progress.isOpen(d) &&
        (d.weekNumber > last.weekNumber ||
          (d.weekNumber === last.weekNumber &&
            (order.get(d.dayId) ?? 0) > (order.get(last.dayId) ?? -1))),
    ) ?? null
  );
}

const positionOf = (w: RunWorkout): Position => ({
  weekNumber: w.weekNumber ?? 0,
  dayId: w.dayId ?? '',
});

export function runProgress(
  program: JsonRecord,
  changes: readonly SlotChangeRef[],
  run: RunState,
  allWorkouts: readonly RunWorkout[],
): RunProgress {
  const workouts = allWorkouts
    .filter((w) => w.programId === run.programId && w.cycle === run.cycle)
    .sort((a, b) => a.startedAt.localeCompare(b.startedAt));
  const days = trainingDays(program, changes, run.cycle);
  const isCompleted = (p: Position) =>
    workouts.some((w) => same(positionOf(w), p) && w.completedAt !== null);
  const isSkipped = (p: Position) =>
    !isCompleted(p) && (run.skipped ?? []).some((s) => s.cycle === run.cycle && same(s, p));
  const isOpen = (p: Position) => !isCompleted(p) && !isSkipped(p);
  const checks = { isCompleted, isSkipped, isOpen };
  let next: Position | null = null;
  const pointer = run.pointer;
  if (pointer !== null) {
    const superseded = workouts.some((w) => w.startedAt >= pointer.setAt);
    const day = days.find((d) => same(d, pointer));
    if (!superseded && isOpen(pointer) && day !== undefined) next = day;
  }
  next ??= followingDay(program, days, workouts, checks);
  const isRest = (p: Position) => !days.some((d) => same(d, p));
  return {
    days,
    workouts,
    ...checks,
    next,
    statusOf: (p) => {
      if (isCompleted(p)) return 'done';
      if (isSkipped(p)) return 'skipped';
      if (workouts.some((w) => same(positionOf(w), p))) return 'in_progress';
      if (isRest(p)) return 'rest';
      return next !== null && same(next, p) ? 'up_next' : 'planned';
    },
  };
}

/** The day to train now; null once every training day of the cycle lies behind the run. */
export function nextPosition(
  program: JsonRecord,
  changes: readonly SlotChangeRef[],
  run: RunState,
  allWorkouts: readonly RunWorkout[],
): Position | null {
  return runProgress(program, changes, run, allWorkouts).next;
}
