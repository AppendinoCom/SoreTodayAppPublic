import { fromLocalInput } from '../lib/format';
import type { DistanceUnit } from '../prefs/appPrefs';
import { parseDistance, parseTime, toMeters } from './amounts';
import { detailsOf, type DetailsForm } from './details';
import type { ActivityId, CardioActivity, NewCardioSession } from './types';
import { t } from '../text/text';

/** A finished session as its form holds it. */
export interface CardioLogForm {
  activity: ActivityId;
  /** What another activity was. */
  name: string;
  /** A datetime-local value. */
  startedAt: string;
  time: string;
  distance: string;
  details: DetailsForm;
}

/** A swim is typed in metres; anything else in the lifter's unit. */
export const distanceUnitOf = (activity: ActivityId, unit: DistanceUnit): 'm' | DistanceUnit =>
  activity === 'swim' ? 'm' : unit;

/** Metres of a distance as typed in `unit`; null for none, undefined for what cannot be read. */
export function metersOf(text: string, unit: 'm' | DistanceUnit): number | null | undefined {
  if (text.trim() === '') return null;
  const value = parseDistance(text);
  if (value === null) return undefined;
  return unit === 'm' ? value : toMeters(value, unit);
}

/** The one write a finished session takes, or why it cannot be logged. */
export function cardioLogRequest(
  form: CardioLogForm,
  activity: CardioActivity,
  unit: DistanceUnit,
  now: Date,
): { session: NewCardioSession } | { error: string } {
  if (form.startedAt === '') return { error: t('Pick when it started.') };
  const seconds = parseTime(form.time);
  if (seconds === null) return { error: t('Enter how long it took.') };
  const name = form.name.trim();
  if (form.activity === 'other' && name === '') return { error: t('Name the activity.') };
  const started_at = fromLocalInput(form.startedAt);
  if (Date.parse(started_at) + seconds * 1000 > now.getTime())
    return { error: t('A finished session ends before now.') };
  const meters = activity.has_distance
    ? metersOf(form.distance, distanceUnitOf(form.activity, unit))
    : null;
  if (meters === undefined) return { error: t('The distance is a number.') };
  const read = detailsOf(form.details, activity);
  if ('error' in read) return read;
  return {
    session: {
      ...{ activity: form.activity, started_at, seconds },
      ...(form.activity === 'other' && { name }),
      ...(meters !== null && { meters }),
      ...(Object.keys(read.details).length > 0 && { details: read.details }),
    },
  };
}
