import { dayBeginsAt, localDay, type LifterCalendar } from '../calendar/lifter-calendar.js';
import type { CardioActivity } from '../cardio/log.js';
import { modalityOf } from '../cardio/modality.js';
import { weightOfZone } from '../cardio/intensity.js';
import { addDays, weekStart } from '../plan/week-plan.js';
import { doseLoad } from '../stats/cardio-load.js';
import type { InfoOf, LogWorkout } from '../stats/log.js';
import { regionOf, type Region } from '../stats/muscles.js';
import { muscleRecovery, type MuscleRecovery, type TimedLoad } from '../stats/recovery.js';
import type { Freshness } from './board.js';
import { plannedCardioLoad } from './demand.js';
import {
  activityOf,
  focusOf,
  isEasyWeek,
  isRest,
  isSkipped,
  legHeavyOf,
  minutesOf,
  ZONE_OF_EFFORT,
  type PlanItem,
} from './item.js';
import { loadOfFocus } from './strength-load.js';

/** How fresh the body will be on the days ahead (the app's `load_forecast.dart`). */

const HOUR = 3_600_000;
/** The hour of a coming day the forecast is for: the morning, before that day's own training. */
const FORECAST_HOUR = 7;
/** The hour a planned item counts as done. */
const PLANNED_HOUR = 12;

/** Hard sets a planned lifting session puts on the muscles of a region it trains. */
const REGION_SETS: Readonly<Record<Region, Readonly<Record<string, number>>>> = {
  legs: { Quads: 6, Glutes: 5, Hamstrings: 4, Adductors: 2, 'Lower Back': 2 },
  chest: { Chest: 6, 'Front Delts': 2, Triceps: 2 },
  back: { Lats: 5, 'Mid Back': 5, 'Rear Delts': 2, Biceps: 2 },
  shoulders: { 'Side Delts': 4, 'Front Delts': 2 },
  arms: { Biceps: 3, Triceps: 3 },
  core: { Abs: 3 },
};
/** Lifting that is not heavy on the legs still works them a little. */
const LIGHT_LEGS_SHARE = 0.5;
/** An intro or deload week does about this share of the usual sets. */
const EASY_WEEK_SHARE = 0.6;
/** Minutes of a hard day of anything that says none. */
const HARD_DAY_MINUTES = 120;

function liftingMuscles(item: PlanItem): Map<string, number> {
  const { regions, legHeavy } = loadOfFocus(focusOf(item) ?? 'fullBody');
  const isHeavy = legHeavyOf(item) ?? legHeavy;
  const share = isEasyWeek(item) ? EASY_WEEK_SHARE : 1;
  const muscles = new Map<string, number>();
  for (const region of regions) {
    const own = region === 'legs' && !isHeavy ? share * LIGHT_LEGS_SHARE : share;
    for (const [muscle, sets] of Object.entries(REGION_SETS[region]))
      muscles.set(muscle, (muscles.get(muscle) ?? 0) + sets * own);
  }
  return muscles;
}

/** Hard sets per muscle of an item once it is done; none for a rest day or a skipped item. */
export function plannedMuscles(item: PlanItem): ReadonlyMap<string, number> {
  if (isRest(item) || isSkipped(item)) return new Map();
  if (item.kind === 'strength') return liftingMuscles(item);
  const load = plannedCardioLoad(item);
  if (load !== null) return load.muscles;
  const activity = activityOf(item);
  if (activity?.type !== 'hardDay') return new Map();
  const weight = weightOfZone(ZONE_OF_EFFORT[activity.effort]);
  return doseLoad('other', minutesOf(item) ?? HARD_DAY_MINUTES, weight).muscles;
}

export interface ForecastLog {
  workouts: readonly LogWorkout[];
  infoOf: InfoOf;
  cardio: readonly CardioActivity[];
  workoutIds: ReadonlySet<string>;
  calendar: LifterCalendar;
}

/**
 * Whether what was really done on the item's day replaces its estimate: cardio of the same sport,
 * or a workout started from it.
 */
export function isReplaced(
  item: PlanItem,
  { cardio, workoutIds, calendar }: Pick<ForecastLog, 'cardio' | 'workoutIds' | 'calendar'>,
): boolean {
  const { workoutId } = item.document;
  if (typeof workoutId === 'string' && workoutIds.has(workoutId)) return true;
  const type = activityOf(item)?.type;
  return cardio.some(
    ({ at, modality }) =>
      modalityOf(modality).activityType === type && localDay(at, calendar) === item.day,
  );
}

/** The moment the forecast is made at, on the lifter's day. */
export interface ForecastMoment {
  now: Date;
  today: string;
}

/** The planned load still to come before `until`, each item at midday of its day or now. */
function loadsBefore(
  items: readonly PlanItem[],
  log: ForecastLog,
  { now, today }: ForecastMoment,
  until: number,
): TimedLoad[] {
  return items.flatMap((item) => {
    if (isReplaced(item, log)) return [];
    const isGone = item.day < today;
    if (isGone && activityOf(item)?.isDone !== true) return [];
    const midday = Date.parse(dayBeginsAt(item.day, log.calendar)) + PLANNED_HOUR * HOUR;
    const at = isGone ? midday : Math.max(midday, now.getTime());
    const muscles = plannedMuscles(item);
    return at >= until || muscles.size === 0 ? [] : [{ at, muscles }];
  });
}

/**
 * The state of every muscle at `at`, the plans before then counted as done, each by the same load
 * as when it is logged. At `now` or before it is the present state: the log alone.
 */
export function forecastAt(
  at: Date,
  items: readonly PlanItem[],
  log: ForecastLog,
  moment: ForecastMoment,
): MuscleRecovery[] {
  if (at.getTime() <= moment.now.getTime())
    return muscleRecovery(log.workouts, log.infoOf, moment.now);
  return muscleRecovery(
    log.workouts,
    log.infoOf,
    at,
    loadsBefore(items, log, moment, at.getTime()),
  );
}

const morningOf = (day: string, calendar: LifterCalendar): Date =>
  new Date(Date.parse(dayBeginsAt(day, calendar)) + FORECAST_HOUR * HOUR);

/** The mornings of the days after today up to Sunday, by day. */
export function weekForecast(
  items: readonly PlanItem[],
  log: ForecastLog,
  moment: ForecastMoment,
): Map<string, MuscleRecovery[]> {
  const { today } = moment;
  const monday = weekStart(today);
  const ahead = Array.from({ length: 7 }, (_, i) => addDays(monday, i)).filter((d) => d > today);
  return new Map(
    ahead.map((day) => [day, forecastAt(morningOf(day, log.calendar), items, log, moment)]),
  );
}

/** The mean freshness of the muscles of a region. */
export const freshnessIn =
  (muscles: readonly MuscleRecovery[]): Freshness =>
  (region) => {
    const own = muscles.filter(({ muscle }) => regionOf(muscle) === region);
    if (own.length === 0) return 1;
    return own.reduce((sum, { freshness }) => sum + freshness, 0) / own.length;
  };

/** Coarsely: a forecast cannot know a percentage. */
export const BANDS = ['fresh', 'recovering', 'tired'] as const;
export type Band = (typeof BANDS)[number];

const LEG_MUSCLES = ['Quads', 'Hamstrings', 'Glutes', 'Calves'];
const UPPER_MUSCLES = ['Chest', 'Lats', 'Mid Back', 'Front Delts', 'Side Delts'];

function bandOf(freshness: number): Band {
  if (freshness >= 0.85) return 'fresh';
  return freshness >= 0.6 ? 'recovering' : 'tired';
}

/** The legs and the upper body, each by its least fresh big muscle. */
export function partsOf(muscles: readonly MuscleRecovery[]): { legs: Band; upper: Band } {
  const least = (names: readonly string[]) =>
    Math.min(
      1,
      ...muscles.filter(({ muscle }) => names.includes(muscle)).map(({ freshness }) => freshness),
    );
  return { legs: bandOf(least(LEG_MUSCLES)), upper: bandOf(least(UPPER_MUSCLES)) };
}
