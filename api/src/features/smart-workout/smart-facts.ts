import type { RowWriter } from '../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import type { LifterCalendar } from '../../engine/calendar/lifter-calendar.js';
import type { CardioActivity } from '../../engine/cardio/log.js';
import type { CardioPrefs } from '../../engine/cardio/prefs.js';
import { strengthAdvice, type DayAdvice } from '../../engine/generator/day-advice.js';
import { infoOfLift, type LiftExercise } from '../../engine/generator/lift-exercise.js';
import type { PastWorkout } from '../../engine/generator/past.js';
import { smartSettings, type SmartSettings } from '../../engine/generator/smart-settings.js';
import { todayTraining, type TodayTraining } from '../../engine/generator/today.js';
import type { GymHere } from '../../engine/loads/gym-loads.js';
import type { InfoOf } from '../../engine/stats/log.js';
import type { PlanItem } from '../../engine/week-planner/item.js';
import { ApiError } from '../../plugins/api-error.js';

/** The week as the planner knows it, with the log. */
export interface WeekAround {
  now: Date;
  today: string;
  calendar: LifterCalendar;
  workouts: PastWorkout[];
  workoutIds: ReadonlySet<string>;
  cardio: CardioActivity[];
  stored: PlanItem[];
  upcoming: PlanItem[];
  isAccepted: boolean;
  liftingLeft: number;
  /** Cardio planned for today and not done yet, in its order. */
  cardioLeft: PlanItem[];
  cardioPrefs: CardioPrefs;
  cardioMinutesLeft: number;
}

export interface NamedGym extends GymHere {
  id: string;
  name: string;
}

export interface SmartExercise extends LiftExercise {
  movement_id: string | null;
  thumbnail_url: string | null;
}

export interface SmartDeps {
  scope: UserScope;
  writer: RowWriter;
  now: () => Date;
  newId: () => string;
  isManaged: (userId: string) => Promise<boolean>;
  week(trx: UserTransaction, today: string | undefined): Promise<WeekAround>;
  /** Every exercise the lifter could be handed: theirs over the library's. */
  exercises(trx: UserTransaction): Promise<SmartExercise[]>;
  /** The gym trained at now, and the lifter's gyms. */
  gyms(trx: UserTransaction): Promise<{ now: NamedGym | null; own: NamedGym[] }>;
  /** The settings of the app, by key. */
  settings(trx: UserTransaction): Promise<ReadonlyMap<string, unknown>>;
  /** Keeps an item of the weekly plan as it is given. */
  saveItem(trx: UserTransaction, userId: string, item: PlanItem): Promise<void>;
  saveRoutine(
    userId: string,
    routine: { name: string; slots: Record<string, unknown>[]; progression: string | null },
  ): Promise<{ id: string }>;
}

/** Everything a Smart workout is put together from. */
export interface SmartFacts extends WeekAround {
  exercises: ReadonlyMap<string, SmartExercise>;
  infoOf: InfoOf;
  gyms: { now: NamedGym | null; own: NamedGym[] };
  stored: PlanItem[];
  settings: SmartSettings;
  /** The settings as stored, for the day's Readiness answer. */
  rawSettings: ReadonlyMap<string, unknown>;
  training: TodayTraining;
  advice: DayAdvice;
}

export async function readFacts(
  deps: SmartDeps,
  trx: UserTransaction,
  today: string | undefined,
): Promise<SmartFacts> {
  const week = await deps.week(trx, today);
  const exercises = new Map((await deps.exercises(trx)).map((each) => [each.id, each]));
  const rawSettings = await deps.settings(trx);
  const infoOf: InfoOf = (id) => {
    const exercise = exercises.get(id);
    return exercise === undefined ? undefined : infoOfLift(exercise);
  };
  const { now, calendar, workouts, liftingLeft, upcoming } = week;
  const training = todayTraining({ workouts, infoOf, now, calendar });
  return {
    ...week,
    ...{ exercises, infoOf, rawSettings, training },
    gyms: await deps.gyms(trx),
    settings: smartSettings(rawSettings),
    advice: strengthAdvice(training, { today: week.today, leftToday: liftingLeft, upcoming }),
  };
}

/** The gym asked for: null for none, the one trained at now when not said. */
export function gymOf({ gyms }: SmartFacts, id: string | null | undefined): NamedGym | null {
  if (id === null) return null;
  if (id === undefined || id === gyms.now?.id) return gyms.now;
  const gym = gyms.own.find((each) => each.id === id);
  if (gym === undefined) throw new ApiError(404, 'not_found', 'No such gym');
  return gym;
}

export function exerciseOf({ exercises }: SmartFacts, id: string): SmartExercise {
  const exercise = exercises.get(id);
  if (exercise === undefined) throw new ApiError(404, 'not_found', 'No such exercise');
  return exercise;
}
