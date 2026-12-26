import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import type { JsonRecord, SlotChangeRef } from '../../engine/plan/program-day.js';
import {
  runProgress,
  startsOnOf,
  type RunProgress,
  type RunState,
} from '../../engine/plan/run-position.js';
import {
  LEFTOVER_SETTINGS,
  leftoverAnswerOf,
  leftoverBehaviorOf,
  leftoverKey,
  leftoverPrompt,
  weekLeftover,
  type LeftoverPrompt,
  type WeekLeftover,
} from '../../engine/plan/week-leftover.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import type { ActiveRun, PlanRepository } from './plan.repository.js';

/** The current cycle of a run with what is finished, skipped and up next. */
export interface RunCycle {
  active: ActiveRun;
  document: JsonRecord;
  changes: SlotChangeRef[];
  progress: RunProgress;
  /** Null when not asked for, for a run that waits, or without a leftover. */
  leftover: LeftoverState | null;
  /** The day the run begins while that lies ahead; null once begun, or when not asked for. */
  startsOn: string | null;
}

/** The lifter's changes of a run, as the engine reads them. */
export const changeRefs = (active: ActiveRun): SlotChangeRef[] =>
  active.changes.map((c) => ({
    slotId: c.data.slot_id,
    cycle: c.data.cycle,
    weekNumber: c.data.week_number,
    dayId: c.data.day_id,
    patch: c.data.patch,
    changedAt: c.data.changed_at,
  }));

/**
 * The run's cycle; with `at`, also the leftover of the week up next. With the setting "Start the
 * next week" an unanswered leftover counts as skipped already, so every view agrees before an app
 * stores the skip.
 */
export async function runCycleOf(
  repository: PlanRepository,
  trx: UserTransaction,
  active: ActiveRun,
  at?: { now: Date; calendar?: LifterCalendar },
): Promise<RunCycle> {
  const document = active.program.data.document as JsonRecord;
  const changes = changeRefs(active);
  const run = active.run.data;
  const workouts = (await repository.runWorkouts(trx, active.program.id, run.cycle)).map((w) => ({
    id: w.id,
    startedAt: w.data.started_at,
    completedAt: w.data.completed_at,
    programId: w.data.program_id,
    cycle: w.data.cycle,
    weekNumber: w.data.week_number,
    dayId: w.data.day_id,
  }));
  const state: RunState = {
    programId: active.program.id,
    cycle: run.cycle,
    pointer:
      run.next_week_number !== null && run.next_day_id !== null && run.next_set_at !== null
        ? { weekNumber: run.next_week_number, dayId: run.next_day_id, setAt: run.next_set_at }
        : null,
    skipped: run.skipped_days.map((s) => ({
      cycle: s.cycle,
      weekNumber: s.week_number,
      dayId: s.day_id,
    })),
  };
  const progress = runProgress(document, changes, state, workouts);
  const parts = { active, document, changes, progress, leftover: null };
  if (at === undefined) return { ...parts, startsOn: null };
  const calendar = at.calendar ?? (await readLifterCalendar(trx));
  const startsOn = startsOnOf(run.started_at, localDay(at.now, calendar), calendar);
  const cycle = { ...parts, startsOn };
  if (run.paused_at !== null || startsOn !== null) return cycle;
  const leftover = await leftoverStateOf(trx, cycle, at.now, calendar);
  if (leftover?.prompt !== 'skip_rest') return { ...cycle, leftover };
  const skipped = [
    ...(state.skipped ?? []),
    ...leftover.leftover.days.map((d) => ({ cycle: run.cycle, ...d })),
  ];
  return {
    ...cycle,
    progress: runProgress(document, changes, { ...state, skipped }, workouts),
    leftover,
  };
}

/** A leftover with what Today does about it, by the lifter's settings. */
export interface LeftoverState {
  leftover: WeekLeftover;
  prompt: LeftoverPrompt;
}

async function leftoverSettings(trx: UserTransaction): Promise<Map<string, unknown>> {
  const rows = await trx
    .selectFrom('settings')
    .select(['id', 'value'])
    .where('id', 'in', Object.values(LEFTOVER_SETTINGS))
    .where('deleted_at', 'is', null)
    .execute();
  return new Map(rows.map((row) => [row.id, row.value as unknown]));
}

/** The leftover of the week up next, if any, on the lifter's calendar at `now`. */
async function leftoverStateOf(
  trx: UserTransaction,
  cycle: Pick<RunCycle, 'active' | 'progress'>,
  now: Date,
  calendar: LifterCalendar,
): Promise<LeftoverState | null> {
  const leftover = weekLeftover(cycle.progress, now, calendar);
  if (leftover === null) return null;
  const settings = await leftoverSettings(trx);
  const prompt = leftoverPrompt(leftover, {
    key: leftoverKey(cycle.active.program.id, cycle.active.run.data.cycle, leftover.weekNumber),
    behavior: leftoverBehaviorOf(settings.get(LEFTOVER_SETTINGS.behavior)),
    answer: leftoverAnswerOf(settings.get(LEFTOVER_SETTINGS.answer)),
    today: localDay(now, calendar),
  });
  return { leftover, prompt };
}
