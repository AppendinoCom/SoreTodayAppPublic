import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { localDay, type LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import type { CardioActivity } from '../../engine/cardio/log.js';
import { CARDIO_PREFS_KEY, prefsOf, type CardioPrefs } from '../../engine/cardio/prefs.js';
import type { PastWorkout } from '../../engine/generator/past.js';
import { isRecord } from '../../engine/plan/program-day.js';
import type { Position } from '../../engine/plan/run-position.js';
import type { WeekKind } from '../../engine/plan/week-kind.js';
import { addDays, weekStart } from '../../engine/plan/week-plan.js';
import { cardioOfLog } from '../../engine/stats/cardio-period.js';
import type { ExerciseInfo, InfoOf, LogWorkout } from '../../engine/stats/log.js';
import { weekActuals, type DayActual } from '../../engine/week-planner/actuals.js';
import {
  plannerProfile,
  type PlannerProfile,
  type ProgramWeek,
  type WeekRoutine,
} from '../../engine/week-planner/candidates.js';
import { activityOf, type PlanItem } from '../../engine/week-planner/item.js';
import type { ProgramAhead } from '../../engine/week-planner/program-ahead.js';
import { ApiError } from '../../plugins/api-error.js';

/** The app's settings of the planner and the training profile. */
const PLANNER_SETTING = 'weekPlanner';
const TRAINING_PROFILE_KEY = 'trainingProfile';

/** The program run the lifter follows, with where it stands. */
export interface FollowedProgram extends ProgramWeek, ProgramAhead {
  isTrained: (day: Position) => boolean;
  /** How the training days of the program's week stand. */
  tally: { done: number; planned: number };
}

/** What the lifter's program or their own week of routines asks of the week. */
export interface Lifting {
  /** The run they follow; null without one or while it is paused. */
  run: FollowedProgram | null;
  /** Their routines by day, this week's moves applied; empty without a week of their own. */
  routineDays: readonly { day: string; routineId: string | null }[];
  routines: ReadonlyMap<string, WeekRoutine>;
}

/** The weekly plan's items, read and written inside a transaction. */
export interface WeekStore {
  between(trx: UserTransaction, from: string, to: string): Promise<PlanItem[]>;
  replace(
    trx: UserTransaction,
    userId: string,
    days: { from: string; to: string },
    items: readonly PlanItem[],
  ): Promise<void>;
  save(trx: UserTransaction, userId: string, item: PlanItem): Promise<void>;
  remove(trx: UserTransaction, userId: string, id: string): Promise<void>;
}

/** Moving the days of this week's program, as they are kept. */
export interface ProgramDayMoves {
  add(
    trx: UserTransaction,
    userId: string,
    move: { from: string; to: string; today: string },
  ): Promise<void>;
  /** Takes the last move of a day back and answers where it had gone. */
  takeBack(trx: UserTransaction, userId: string, from: string): Promise<string | null>;
}

export interface WeekPlannerDeps {
  scope: UserScope;
  now: () => Date;
  newId: () => string;
  isManaged: (userId: string) => Promise<boolean>;
  store: WeekStore;
  moves: ProgramDayMoves;
  log(trx: UserTransaction): Promise<PastWorkout[]>;
  /** Names, muscles and kind of exercises, the lifter's over the library's. */
  infos(trx: UserTransaction, ids: readonly string[]): Promise<ReadonlyMap<string, ExerciseInfo>>;
  settings(trx: UserTransaction, keys: readonly string[]): Promise<ReadonlyMap<string, unknown>>;
  /** What the gym trained at has; null without a gym. */
  equipment(trx: UserTransaction): Promise<readonly string[] | null>;
  lifting(
    trx: UserTransaction,
    at: { now: Date; today: string; calendar: LifterCalendar },
  ): Promise<Lifting>;
}

/** The planner's settings as stored; one rest day is kept until the lifter says otherwise. */
export interface PlannerSetup {
  profile: PlannerProfile;
  hasProfile: boolean;
  minRestDays: number;
  /** Whether the lifter set the planner up. */
  isSetUp: boolean;
  cardio: CardioPrefs;
}

/** Everything the week of a day is worked out from. */
export interface WeekFacts {
  now: Date;
  today: string;
  calendar: LifterCalendar;
  /** The seven days shown, Monday first. */
  days: string[];
  isCurrent: boolean;
  stored: PlanItem[];
  /** The lifter's own activities from today on, next week's too: what matters asks for room. */
  activities: PlanItem[];
  setup: PlannerSetup;
  weekKind: WeekKind;
  lifting: Lifting;
  equipment: readonly string[] | null;
  workouts: PastWorkout[];
  workoutIds: ReadonlySet<string>;
  infoOf: InfoOf;
  cardio: CardioActivity[];
  actuals: DayActual[];
}

function minRestDaysOf(stored: unknown): number {
  const days = isRecord(stored) ? stored['minRestDays'] : undefined;
  if (typeof days !== 'number' || !Number.isInteger(days)) return 1;
  return Math.min(3, Math.max(0, days));
}

async function setupOf({ settings }: WeekPlannerDeps, trx: UserTransaction): Promise<PlannerSetup> {
  const keys = [TRAINING_PROFILE_KEY, PLANNER_SETTING, CARDIO_PREFS_KEY];
  const values = await settings(trx, keys);
  const profile = plannerProfile(values.get(TRAINING_PROFILE_KEY));
  const planner = values.get(PLANNER_SETTING);
  return {
    profile,
    hasProfile: isRecord(values.get(TRAINING_PROFILE_KEY)),
    minRestDays: minRestDaysOf(planner),
    isSetUp: planner !== undefined && planner !== null,
    cardio: prefsOf(values.get(CARDIO_PREFS_KEY), profile.goal),
  };
}

const exerciseOf = (slot: Record<string, unknown>): string[] =>
  typeof slot['exercise'] === 'string' ? [slot['exercise']] : [];

/** Every exercise the week's plans and the log name. */
function exercisesIn({ run, routines }: Lifting, workouts: readonly LogWorkout[]): string[] {
  const days = run === null ? [] : [...run.open, ...scheduledDays(run).map(([, day]) => day)];
  const slots = [
    ...days.flatMap((day) => run?.dayOf(day)?.slots ?? []),
    ...[...routines.values()].flatMap((routine) => routine.slots),
  ];
  const logged = workouts.flatMap((w) => w.exercises.map(({ exerciseId }) => exerciseId));
  return [...new Set([...logged, ...slots.flatMap(exerciseOf)])];
}

/** The program's days of this calendar week, on the days its moves put them. */
export const scheduledDays = ({ calendar, scheduled }: FollowedProgram): [string, Position][] =>
  [...scheduled].map(([day, dayId]) => [day, { weekNumber: calendar.week, dayId }]);

/**
 * The day the lifter is on. A client may say it, as the web knows the lifter's clock better than a
 * calendar no phone has synced; it is never more than a day away from the server's.
 */
function todayOf(asked: string | undefined, now: Date, calendar: LifterCalendar): string {
  const today = localDay(now, calendar);
  if (asked === undefined) return today;
  if (asked < addDays(today, -1) || asked > addDays(today, 1))
    throw new ApiError(400, 'not_today', 'today is not the current day anywhere');
  return asked;
}

/** How far ahead an activity is looked at, as in the app. */
export const UPCOMING_DAYS = 14;

/** The lifter's own activities from a day on. */
export const activitiesFrom = async (
  store: Pick<WeekStore, 'between'>,
  trx: UserTransaction,
  day: string,
): Promise<PlanItem[]> =>
  (await store.between(trx, day, addDays(day, UPCOMING_DAYS))).filter(
    (item) => activityOf(item) !== null,
  );

export async function readWeek(
  deps: WeekPlannerDeps,
  trx: UserTransaction,
  {
    day,
    today: asked,
    utcOffsetMinutes,
  }: {
    day?: string | undefined;
    today?: string | undefined;
    /** Where the lifter is now, from a client that knows; by default as their phone synced it. */
    utcOffsetMinutes?: number;
  },
): Promise<WeekFacts> {
  const now = deps.now();
  const synced = await readLifterCalendar(trx);
  const calendar = utcOffsetMinutes === undefined ? synced : { ...synced, utcOffsetMinutes };
  const today = todayOf(asked, now, calendar);
  const monday = weekStart(day ?? today);
  const isCurrent = monday === weekStart(today);
  const stored = await deps.store.between(trx, monday, addDays(monday, 6));
  const setup = await setupOf(deps, trx);
  const lifting = await deps.lifting(trx, { now, today, calendar });
  const hasProgram = isCurrent && lifting.run !== null;
  const workouts = await deps.log(trx);
  const infos = await deps.infos(trx, exercisesIn(lifting, workouts));
  const infoOf: InfoOf = (id) => infos.get(id);
  const cardio = cardioOfLog(workouts, infoOf);
  return {
    now,
    today,
    calendar,
    days: Array.from({ length: 7 }, (_, i) => addDays(monday, i)),
    isCurrent,
    stored,
    activities: hasProgram ? await activitiesFrom(deps.store, trx, today) : [],
    setup,
    weekKind: isCurrent ? (lifting.run?.kind ?? 'normal') : 'normal',
    lifting,
    equipment: await deps.equipment(trx),
    workouts,
    workoutIds: new Set(workouts.map(({ id }) => id)),
    infoOf,
    cardio,
    actuals: weekActuals(monday, {
      workouts,
      cardio,
      musclesOf: (id) => infoOf(id)?.primaryMuscles ?? [],
      isByDistance: (id) => infoOf(id)?.inputMode === 'distance',
      calendar,
    }),
  };
}
