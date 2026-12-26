import type { ApiClient } from '../../api/client';
import type { LoggedSet } from '../../api/types';
import { fromMeters, parseTime } from '../../cardio/amounts';
import { distanceUnitOf, metersOf } from '../../cardio/cardioLog';
import { detailsChange, detailsForm, detailsOf, type DetailsForm } from '../../cardio/details';
import type { CardioActivity } from '../../cardio/types';
import { formatClock } from '../../lib/format';
import type { DistanceUnit } from '../../prefs/appPrefs';
import { t } from '../../text/text';

/** What the dialog changes: a segment, a new one, or the details of the whole session. */
export type CardioTarget = { activity: CardioActivity; exerciseName: string } & (
  | { mode: 'new'; exerciseId: string; workoutExerciseId: string | null; slotId?: string }
  | { mode: 'edit'; set: LoggedSet }
  | { mode: 'session'; workoutExerciseId: string }
);

export interface CardioSetForm {
  time: string;
  distance: string;
  details: DetailsForm;
}

const setOf = (target: CardioTarget): LoggedSet | null =>
  target.mode === 'edit' ? target.set : null;

export function cardioSetForm(target: CardioTarget, unit: DistanceUnit): CardioSetForm {
  const set = setOf(target);
  const typed = distanceUnitOf(target.activity.id, unit);
  const meters = set?.meters ? (typed === 'm' ? set.meters : fromMeters(set.meters, typed)) : '';
  return {
    time: set?.seconds ? formatClock(set.seconds) : '',
    distance: String(meters),
    details: detailsForm(set?.cardio),
  };
}

/** The writes a form takes, or why it cannot be saved. */
export interface CardioSetWrite {
  fields: { seconds: number; meters: number | null } | null;
  details: Record<string, unknown>;
}

export function cardioSetWrite(
  target: CardioTarget,
  form: CardioSetForm,
  unit: DistanceUnit,
): CardioSetWrite | { error: string } {
  const read = detailsOf(form.details, target.activity);
  if ('error' in read) return read;
  if (target.mode === 'session') {
    if (Object.keys(read.details).length === 0) return { error: t('Fill in at least one detail.') };
    return { fields: null, details: read.details };
  }
  const set = setOf(target);
  const before = cardioSetForm(target, unit);
  // A time left as it was stays to the second it was logged with.
  const seconds = set?.seconds && form.time === before.time ? set.seconds : parseTime(form.time);
  if (seconds === null) return { error: t('Enter how long it took.') };
  const typed = metersOf(form.distance, distanceUnitOf(target.activity.id, unit));
  if (typed === undefined) return { error: t('The distance is a number.') };
  const meters = set && form.distance === before.distance ? set.meters : typed;
  return {
    fields: { seconds, meters },
    details: detailsChange(read.details, target.activity, before.details),
  };
}

type Api = Pick<ApiClient, 'post' | 'patch'>;

const saveDetails = (api: Api, rowId: string, setId: string | null, details: object) =>
  Object.keys(details).length === 0
    ? Promise.resolve()
    : api.patch(`/v1/workout-exercises/${encodeURIComponent(rowId)}/cardio`, {
        ...(setId !== null && { set_id: setId }),
        details,
      });

/** Saves a segment and its details, or details for the whole session. */
export async function saveCardioSet(
  api: Api,
  workoutId: string,
  target: CardioTarget,
  { fields, details }: CardioSetWrite,
): Promise<void> {
  if (target.mode === 'session')
    return void (await saveDetails(api, target.workoutExerciseId, null, details));
  if (target.mode === 'edit') {
    const { id, workout_exercise_id: rowId } = target.set;
    await api.patch(`/v1/sets/${encodeURIComponent(id)}`, fields);
    return void (await saveDetails(api, rowId, id, details));
  }
  const set = await api.post<LoggedSet>(`/v1/workouts/${encodeURIComponent(workoutId)}/sets`, {
    ...{ exercise_id: target.exerciseId, type: 'working', ...fields },
    ...(target.workoutExerciseId && { workout_exercise_id: target.workoutExerciseId }),
    ...(target.slotId !== undefined && { slot_id: target.slotId }),
  });
  await saveDetails(api, set.workout_exercise_id, set.id, details);
}
