import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { DecodedRow } from '../../model/decode.js';
import {
  flat,
  withPlanLoads,
  type PlanLoadResource,
  type PlannedSessionResource,
} from '../../model/resources.js';
import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { PlanLoadsReader } from '../../db/plan-loads.js';
import { dayBeginsAt } from '../../engine/calendar/lifter-calendar.js';
import {
  isRecord,
  resolveRunDay,
  type JsonRecord,
  type SlotChangeRef,
} from '../../engine/plan/program-day.js';
import type { Position } from '../../engine/plan/run-position.js';
import type { LeftoverPrompt } from '../../engine/plan/week-leftover.js';
import { plannedWeek } from '../../engine/plan/week-plan.js';
import { programWeekKind, type WeekKind } from '../../engine/plan/week-kind.js';
import type { PlanRepository } from './plan.repository.js';
import { createProgramDays, type ProgramDayPosition, type ProgramDays } from './program-days.js';
import { changeRefs, runCycleOf, type LeftoverState, type RunCycle } from './run-cycle.js';
import { workoutPlanOf, workoutSlotsOf, type WorkoutPlan } from './workout-plan.js';

/** Exercise names by id, the lifter's over the library's. */
export type ExerciseNames = (
  trx: UserTransaction,
  ids: readonly string[],
) => Promise<Map<string, string>>;

export interface PlannedSlot {
  slot_id: string;
  exercise_id: string | null;
  exercise_name: string | null;
  /** The slot as the plan has it (planned sets, technique, notes); the app's slot document. */
  slot: JsonRecord;
}

export interface RunDayRef {
  week_number: number;
  day_id: string;
  day_name: string | null;
}

/** The week up next began in an earlier calendar week and has days left (ADR 0007). */
export interface TodayLeftover {
  week_number: number;
  /** The open days of that week, in order. */
  days: RunDayRef[];
  /** Where skipping the rest of the week leads; null when it ends the cycle. */
  next_week_day: RunDayRef | null;
  /**
   * What Today does: `ask` the lifter, say the week goes on (`carried_on`), or the week's rest is
   * skipped (`skip_rest`, by the setting "Start the next week"; the day offered is then already
   * the next week's). `none` once answered.
   */
  prompt: LeftoverPrompt;
}

export interface TodayPlan {
  day: string;
  program:
    | (ProgramDayPosition & {
        program_name: string;
        paused: boolean;
        /** When it was paused; null while it runs. */
        paused_at: string | null;
        /** The day it begins while that lies ahead; null once begun. */
        starts_on: string | null;
        /** The training days of the cycle, and how many of them are trained. */
        days_total: number;
        days_done: number;
        /** The program's own choice about tracking effort; null follows the setting. */
        effort: 'on' | 'off' | null;
        /** False once every training day of the cycle is behind the run. */
        has_next_day: boolean;
        day_name: string | null;
        /** The kind of the week; in intro and deload weeks the RIR/RPE target is not chased. */
        week_kind: WeekKind | null;
        slots: PlannedSlot[];
        leftover: TodayLeftover | null;
        /** What the planned percentages of the day come to; left out without any. */
        percent_loads?: PlanLoadResource[];
      })
    | null;
  week_plan: {
    routine_id: string | null;
    routine_name: string | null;
    /** The seven days of the week, Monday first, moves applied. */
    week: { day: string; routine_id: string | null }[];
  };
  /** The items of the weekly plan on the day, in their order. */
  planned_sessions: PlannedSessionResource[];
}

export interface PlanService extends ProgramDays {
  today(userId: string, day: string): Promise<TodayPlan>;
  /** The slots each workout was planned with; none for one without a plan. */
  plannedSlots(
    trx: UserTransaction,
    workouts: readonly DecodedRow<'workouts'>[],
  ): Promise<JsonRecord[][]>;
  /** The plan of a workout with its names. */
  workoutPlan(trx: UserTransaction, workout: DecodedRow<'workouts'>): Promise<WorkoutPlan>;
  /** The run of a program: its document with the lifter's changes; null without a live one. */
  plannedRun(
    trx: UserTransaction,
    programId: string,
  ): Promise<{ document: JsonRecord; changes: SlotChangeRef[] } | null>;
  /** The kind of the week the active run is in; normal without a run or a day ahead. */
  weekKind(trx: UserTransaction): Promise<WeekKind>;
}

function dayRef(cycle: RunCycle, p: Position): RunDayRef {
  const day = resolveRunDay(cycle.document, cycle.changes, {
    cycle: cycle.active.run.data.cycle,
    weekNumber: p.weekNumber,
    dayId: p.dayId,
  });
  return { week_number: p.weekNumber, day_id: p.dayId, day_name: day?.name ?? null };
}

function leftoverView(cycle: RunCycle, state: LeftoverState | null): TodayLeftover | null {
  if (state === null) return null;
  const { leftover, prompt } = state;
  return {
    week_number: leftover.weekNumber,
    days: leftover.days.map((d) => dayRef(cycle, d)),
    next_week_day: leftover.nextWeekDay === null ? null : dayRef(cycle, leftover.nextWeekDay),
    prompt,
  };
}

function plannedSlot(slot: JsonRecord, known: Map<string, string>): PlannedSlot {
  const exerciseId = typeof slot['exercise'] === 'string' ? slot['exercise'] : null;
  return {
    slot_id: String(slot['id']),
    exercise_id: exerciseId,
    exercise_name: exerciseId === null ? null : (known.get(exerciseId) ?? null),
    slot: isRecord(slot) ? slot : {},
  };
}

const effortChoice = (value: unknown): 'on' | 'off' | null =>
  value === 'on' || value === 'off' ? value : null;

export interface PlanDeps {
  scope: UserScope;
  repository: PlanRepository;
  names: ExerciseNames;
  planLoads: PlanLoadsReader;
  now: () => Date;
}

async function programToday(
  { repository, names, planLoads }: PlanDeps,
  trx: UserTransaction,
  today: string,
): Promise<TodayPlan['program']> {
  const active = await repository.activeRun(trx);
  if (active === null) return null;
  const calendar = await readLifterCalendar(trx);
  const run = await runCycleOf(repository, trx, active, {
    now: new Date(dayBeginsAt(today, calendar)),
    calendar,
  });
  const { document, changes } = run;
  const next = run.progress.next;
  const cycle = active.run.data.cycle;
  const base = {
    program_id: active.program.id,
    program_name: active.program.data.name,
    cycle,
    paused: active.run.data.paused_at !== null,
    paused_at: active.run.data.paused_at,
    starts_on: run.startsOn,
    days_total: run.progress.days.length,
    days_done: run.progress.days.filter((at) => run.progress.isCompleted(at)).length,
    effort: effortChoice(document['effort']),
    leftover: leftoverView(run, run.leftover),
  };
  if (next === null)
    return {
      ...base,
      week_number: 0,
      day_id: '',
      has_next_day: false,
      day_name: null,
      week_kind: null,
      slots: [],
    };
  const day = resolveRunDay(document, changes, {
    cycle,
    weekNumber: next.weekNumber,
    dayId: next.dayId,
  });
  const slots = day?.slots ?? [];
  const ids = slots.flatMap((slot) =>
    typeof slot['exercise'] === 'string' ? [slot['exercise']] : [],
  );
  const known = await names(trx, ids);
  const [loads] = await planLoads(trx, [slots]);
  return {
    ...base,
    week_number: next.weekNumber,
    day_id: next.dayId,
    has_next_day: true,
    day_name: day?.name ?? null,
    week_kind: programWeekKind(document, next.weekNumber),
    slots: slots.map((slot) => plannedSlot(slot, known)),
    ...withPlanLoads(loads),
  };
}

async function weekToday(
  repository: PlanRepository,
  trx: UserTransaction,
  day: string,
): Promise<TodayPlan['week_plan']> {
  const plan = new Map(
    (await repository.weekPlan(trx)).map((row) => [Number(row.id), row.data.routine_id]),
  );
  const moves = (await repository.dayMoves(trx)).map((row) => ({
    from: row.data.from_day,
    to: row.data.to_day,
    movedAt: row.data.moved_at,
  }));
  const week = plannedWeek(plan, moves, day);
  const routineId = week.find((d) => d.day === day)?.routineId ?? null;
  const [routine] = routineId === null ? [] : await repository.routines(trx, [routineId]);
  return {
    routine_id: routine?.id ?? null,
    routine_name: routine?.data.name ?? null,
    week: week.map((d) => ({ day: d.day, routine_id: d.routineId })),
  };
}

export function createPlanService(deps: PlanDeps): PlanService {
  const { scope, repository, now } = deps;
  const days = createProgramDays(repository, now);

  async function weekKind(trx: UserTransaction): Promise<WeekKind> {
    const active = await repository.activeRun(trx);
    if (active === null) return 'normal';
    const { document, progress } = await runCycleOf(repository, trx, active, { now: now() });
    return progress.next === null ? 'normal' : programWeekKind(document, progress.next.weekNumber);
  }

  return {
    ...days,
    plannedSlots: (trx, workouts) => workoutSlotsOf(repository, trx, workouts),
    workoutPlan: (trx, workout) => workoutPlanOf(repository, trx, workout),
    async plannedRun(trx, programId) {
      const run = await repository.runOf(trx, programId);
      if (run === null) return null;
      return { document: run.program.data.document as JsonRecord, changes: changeRefs(run) };
    },
    weekKind,
    today: (userId, day) =>
      scope(userId, async (trx) => ({
        day,
        program: await programToday(deps, trx, day),
        week_plan: await weekToday(repository, trx, day),
        planned_sessions: (await repository.plannedSessions(trx, day)).map(flat),
      })),
  };
}
