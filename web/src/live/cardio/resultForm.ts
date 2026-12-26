import { fromMeters, parseTime } from '../../cardio/amounts';
import { distanceUnitOf, metersOf } from '../../cardio/cardioLog';
import { detailsChange, detailsForm, detailsOf, type DetailsForm } from '../../cardio/details';
import type { CardioActivity } from '../../cardio/types';
import { formatClock } from '../../lib/format';
import type { DistanceUnit } from '../../prefs/appPrefs';
import type { SessionResult } from './session';
import { t } from '../../text/text';

/** What a session came to as its form holds it: the lifter's own words for all of it. */
export interface ResultForm {
  time: string;
  distance: string;
  details: DetailsForm;
}

export function resultForm(
  { seconds, meters }: { seconds: number; meters: number | null },
  details: Readonly<Record<string, unknown>> | null,
  { id }: Pick<CardioActivity, 'id'>,
  unit: DistanceUnit,
): ResultForm {
  const shown =
    meters === null ? '' : distanceUnitOf(id, unit) === 'm' ? meters : fromMeters(meters, unit);
  return {
    time: seconds > 0 ? formatClock(seconds) : '',
    distance: String(shown),
    details: detailsForm(details),
  };
}

/** What was typed, or why it cannot be saved. A detail that `had` a value and was emptied goes. */
export function resultOf(
  form: ResultForm,
  had: DetailsForm,
  activity: CardioActivity,
  unit: DistanceUnit,
): { result: SessionResult } | { error: string } {
  const seconds = parseTime(form.time);
  if (seconds === null) return { error: t('Enter how long it took.') };
  const meters = activity.has_distance
    ? metersOf(form.distance, distanceUnitOf(activity.id, unit))
    : null;
  if (meters === undefined) return { error: t('The distance is a number.') };
  const read = detailsOf(form.details, activity);
  if ('error' in read) return read;
  return { result: { seconds, meters, details: detailsChange(read.details, activity, had) } };
}
