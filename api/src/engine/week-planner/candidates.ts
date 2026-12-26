import { DEFAULT_GOAL, TRAINING_GOALS, type TrainingGoal } from '../cardio/prefs.js';
import { isRecord, type JsonRecord, type ResolvedDay } from '../plan/program-day.js';
import type { RunCalendar } from '../plan/run-calendar.js';
import type { Position } from '../plan/run-position.js';
import type { WeekKind } from '../plan/week-kind.js';
import { plannedWeek, weekdayOf, type DayMove } from '../plan/week-plan.js';
import type { Focus } from './item.js';
import type { StrengthCandidate, StrengthPlan } from './plan-week.js';
import {
  focusOfLoad,
  loadOfFocus,
  loadOfSlots,
  minutesOfSlots,
  type MusclesOf,
} from './strength-load.js';

/**
 * The strength sessions a week should have, from the program the lifter follows, their own week of
 * routines or their split (the app's `strength_sources.dart`, `program_week.dart`).
 */

/** The training profile, as far as the planner reads it. */
export interface PlannerProfile {
  goal: TrainingGoal;
  daysPerWeek: number;
  sessionMinutes: number;
  split: 'fullBody' | 'upperLower' | 'pushPullLegs';
}

const SPLITS = ['fullBody', 'upperLower', 'pushPullLegs'] as const;

function wholeWithin(value: unknown, min: number, max: number, other: number): number {
  const isWhole = typeof value === 'number' && Number.isInteger(value);
  return isWhole && value >= min && value <= max ? value : other;
}

/** The split that fits the days: whole body up to three, upper and lower at four, else in three. */
function splitFor(daysPerWeek: number): PlannerProfile['split'] {
  if (daysPerWeek <= 3) return 'fullBody';
  return daysPerWeek === 4 ? 'upperLower' : 'pushPullLegs';
}

/** The stored profile; anything missing or unknown keeps its default. */
export function plannerProfile(stored: unknown): PlannerProfile {
  const json = isRecord(stored) ? stored : {};
  const daysPerWeek = wholeWithin(json['daysPerWeek'], 1, 7, 3);
  return {
    goal: TRAINING_GOALS.find((goal) => goal === json['goal']) ?? DEFAULT_GOAL,
    daysPerWeek,
    sessionMinutes: wholeWithin(json['sessionMinutes'], 10, 240, 60),
    split: SPLITS.find((split) => split === json['split']) ?? splitFor(daysPerWeek),
  };
}

const SPLIT_DAYS: Readonly<Record<PlannerProfile['split'], readonly Focus[]>> = {
  fullBody: ['fullBody'],
  upperLower: ['upper', 'lower'],
  pushPullLegs: ['push', 'pull', 'legs'],
};

/** The Smart sessions still needed, each the next day of the split from where the week stands. */
export function smartCandidates(profile: PlannerProfile, doneDays: number): StrengthCandidate[] {
  const split = SPLIT_DAYS[profile.split];
  const left = Math.max(0, profile.daysPerWeek - doneDays);
  return Array.from({ length: left }, (_, i) => {
    const focus = split[(doneDays + i) % split.length] as Focus;
    const load = loadOfFocus(focus);
    return {
      plan: { source: 'smart', focus, ...(load.legHeavy ? { legHeavy: true } : {}) },
      load,
      minutes: profile.sessionMinutes,
      reason: 'splitRotation',
      title: null,
      weekday: null,
    };
  });
}

/** A routine or a program day as a candidate: what it trains and how long it takes. */
function candidateOf(
  { name, slots }: { name: string; slots: readonly JsonRecord[] },
  plan: StrengthPlan,
  at: Pick<StrengthCandidate, 'weekday' | 'reason'>,
  musclesOf: MusclesOf,
): StrengthCandidate {
  const load = loadOfSlots(slots, musclesOf);
  const focus = focusOfLoad(load);
  return {
    plan: {
      ...plan,
      ...(focus === null ? {} : { focus }),
      ...(load.legHeavy ? { legHeavy: true } : {}),
    },
    load,
    minutes: minutesOfSlots(slots),
    title: name,
    ...at,
  };
}

/**
 * The program days of the calendar week of `today` by day, after its moves; one without exercises
 * in this week is not among them. None without a schedule.
 */
export function programDaysOfWeek(
  calendar: RunCalendar,
  moves: readonly DayMove[],
  today: string,
): Map<string, string> {
  if (!calendar.hasSchedule) return new Map();
  return new Map(
    plannedWeek(calendar.daysOf(calendar.week), moves, today).flatMap(({ day: date, routineId }) =>
      routineId === null ? [] : [[date, routineId] as const],
    ),
  );
}

export interface ProgramWeek {
  programId: string;
  /** The week the run is in. */
  weekNumber: number;
  kind: WeekKind;
  /** The training days of that week not finished yet, in the program's order. */
  open: readonly Position[];
  /** The plan of a day of the run. */
  dayOf: (day: Position) => ResolvedDay | null;
  calendar: RunCalendar;
  /** The days of this calendar week (`programDaysOfWeek`), those of program week `calendar.week`. */
  scheduled: ReadonlyMap<string, string>;
  /** Whether the lifter moved days of this calendar week. */
  hasMoves: boolean;
}

/** The weekday of each program day, by the schedule or where this week's moves put it. */
function weekdaysOf({ calendar, scheduled, hasMoves }: ProgramWeek): Map<string, number> {
  const usual = [...calendar.schedule].map(([weekday, dayId]) => [dayId, weekday] as const);
  const moved = [...scheduled].map(([day, dayId]) => [dayId, weekdayOf(day)] as const);
  return new Map([...usual, ...(hasMoves ? moved : [])]);
}

/**
 * The program days still to train, on their weekday or wherever the planner puts them. Once the
 * program week of this calendar week is behind the run, a weekday it leaves free is a later
 * week's: a day of the next one is not trained on it.
 */
export function programCandidates(week: ProgramWeek, musclesOf: MusclesOf): StrengthCandidate[] {
  const { programId, weekNumber, kind, calendar } = week;
  const weekdays = weekdaysOf(week);
  const here = calendar.week === weekNumber ? null : calendar.daysOf(calendar.week);
  return week.open.flatMap((position) => {
    const { dayId } = position;
    const day = week.dayOf(position);
    const weekday = weekdays.get(dayId) ?? null;
    if (day === null || (weekday !== null && here?.has(weekday) === false)) return [];
    const plan: StrengthPlan = {
      source: 'program',
      programId,
      weekNumber,
      dayId,
      ...(kind === 'normal' ? {} : { easyWeek: kind }),
    };
    const reason = weekday === null ? 'programNext' : 'programSchedule';
    return [candidateOf(day, plan, { weekday, reason }, musclesOf)];
  });
}

/** A routine as its document has it. */
export interface WeekRoutine {
  id: string;
  name: string;
  slots: readonly JsonRecord[];
}

/** The routines of the lifter's own week still to come from `today` on, each on its day. */
export function routineCandidates(
  week: readonly { day: string; routineId: string | null }[],
  routines: ReadonlyMap<string, WeekRoutine>,
  today: string,
  musclesOf: MusclesOf,
): StrengthCandidate[] {
  return week
    .filter(({ day }) => day >= today)
    .flatMap(({ day, routineId }) => {
      const routine = routineId === null ? undefined : routines.get(routineId);
      if (routine === undefined) return [];
      const plan: StrengthPlan = { source: 'routine', routineId: routine.id };
      const at = { weekday: weekdayOf(day), reason: 'routinePlan' } as const;
      return [candidateOf(routine, plan, at, musclesOf)];
    });
}
