import type { LiveExercise } from '../../api/types';
import { detailsText, doneText, type DetailFields } from '../../cardio/details';
import type { CardioActivity } from '../../cardio/types';
import type { DistanceUnit } from '../../prefs/appPrefs';

/** What the logged parts of a session came to together. */
export interface DoneSession {
  seconds: number;
  meters: number | null;
  /** Those the whole session has: the heart rate over it, the totals of its last part. */
  details: Record<string, unknown> | null;
  parts: number;
}

/** Null while nothing of it is logged. */
export function doneSession({ lines }: Pick<LiveExercise, 'lines'>): DoneSession | null {
  const logged = lines.flatMap((line) => (line.logged === null ? [] : [line.logged]));
  if (logged.length === 0) return null;
  const seconds = logged.reduce((sum, set) => sum + (set.seconds ?? 0), 0);
  const meters = logged.reduce((sum, set) => sum + (set.meters ?? 0), 0);
  const beats = logged.filter((set) => typeof set.cardio?.hr === 'number');
  const long = beats.reduce((sum, set) => sum + (set.seconds ?? 0), 0);
  // Weighed by time: a minute of rest says less than ten of work.
  const hr =
    long === 0 ? null : beats.reduce((sum, set) => sum + set.cardio!.hr! * (set.seconds ?? 0), 0);
  const details = {
    ...logged.at(-1)!.cardio,
    ...(hr !== null && { hr: Math.round(hr / long) }),
  };
  return {
    ...{ seconds, meters: meters > 0 ? meters : null, parts: logged.length },
    details: Object.keys(details).length > 0 ? details : null,
  };
}

/** `30:12 · 6.2 km · 4:52 /km · 148 bpm`. */
export const doneSessionText = (
  done: DoneSession,
  activity: DetailFields & Pick<CardioActivity, 'pace_style'>,
  unit: DistanceUnit,
): string =>
  [...doneText(done, activity.pace_style, unit), ...detailsText(done.details, activity)].join(
    ' · ',
  );
