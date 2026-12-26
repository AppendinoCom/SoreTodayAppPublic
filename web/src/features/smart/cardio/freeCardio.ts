import { parseDistance, parseTime, toMeters } from '../../../cardio/amounts';
import type { ActivityId, CardioActivity } from '../../../cardio/types';
import { formatClock, formatMinutes, formatNumber } from '../../../lib/format';
import type { BeginRequest } from '../../../live/start/startRequest';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { t } from '../../../text/text';

/** Cardio started freely: an activity and what it runs towards (the app's `session_goal.dart`). */

export type GoalKind = 'none' | 'time' | 'distance';

export interface FreeCardio {
  activity: ActivityId;
  kind: GoalKind;
  /** Seconds, or a distance in the activity's own unit; null until one is picked or typed. */
  value: number | null;
}

/** The quick times, in seconds. */
export const TIME_GOALS: readonly number[] = [10, 20, 30, 45, 60].map((minutes) => minutes * 60);

const ON_MACHINE: readonly ActivityId[] = [
  ...(['treadmill', 'rowing', 'bike', 'air-bike', 'elliptical', 'stairs', 'ski-erg'] as const),
];

/** What a goal does here: nothing in a browser measures how far it went. */
export function goalLine({ kind, activity }: FreeCardio): string {
  if (kind === 'none') return t('Runs until you end it.');
  if (kind === 'time') return t('Shows what is left. No pace or zone to keep.');
  return ON_MACHINE.includes(activity)
    ? t('Nothing measures the distance here: end when your machine shows it.')
    : t('Nothing measures the distance here: end when you have covered it.');
}

const IN_METRES: readonly ActivityId[] = ['rowing', 'ski-erg', 'swim'];

/** A rower, a ski erg and a swim count in metres whatever the lifter's unit. */
export const goalUnit = (activity: ActivityId, unit: DistanceUnit): 'm' | DistanceUnit =>
  IN_METRES.includes(activity) ? 'm' : unit;

/** The quick distances of an activity, in its unit; none where it covers no distance. */
export function distanceGoals({ id, has_distance }: CardioActivity, unit: DistanceUnit): number[] {
  if (!has_distance) return [];
  switch (id) {
    case 'swim':
      return [400, 800, 1500, 2000];
    case 'rowing':
    case 'ski-erg':
      return [1000, 2000, 5000, 10_000];
    case 'run':
    case 'treadmill':
      return unit === 'km' ? [3, 5, 10, 21.1] : [1, 3, 5, 13.1];
    case 'walk':
    case 'elliptical':
      return [2, 3, 5, 8];
    case 'hike':
      return [5, 10, 15, 20];
    case 'bike':
    case 'cycle':
    case 'air-bike':
      return [10, 20, 30, 50];
    default:
      return [1, 3, 5, 10];
  }
}

export const timeGoalText = (seconds: number): string =>
  seconds % 60 === 0 ? formatMinutes(seconds / 60) : formatClock(seconds);

export const distanceGoalText = (value: number, unit: 'm' | DistanceUnit): string =>
  `${formatNumber(value, 2)} ${unit}`;

/** The time or the distance typed; null for what is no number above zero. */
export const typedGoal = (kind: GoalKind, text: string): number | null =>
  kind === 'distance' ? parseDistance(text.replace(/\s*m\s*$/i, '')) : parseTime(text);

/** `Treadmill`, `Run outside · 5 km`, and what it is started with. */
export function freeStart(
  { kind, value }: FreeCardio,
  activity: CardioActivity,
  unit: DistanceUnit,
): BeginRequest {
  const { id, name } = activity;
  if (kind === 'none' || value === null)
    return { from: 'cardio', name, cardio: { activity: id, goal: { kind: 'none' } } };
  const own = goalUnit(id, unit);
  const isTime = kind === 'time';
  const amount = isTime || own === 'm' ? value : toMeters(value, own);
  const goal = isTime ? timeGoalText(value) : distanceGoalText(value, own);
  return {
    ...{ from: 'cardio', name: `${name} · ${goal}` },
    cardio: { activity: id, goal: { kind, value: amount } },
  };
}
