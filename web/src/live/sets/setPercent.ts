import type { LiveExercise, LiveSet } from '../../api/types';
import type { PlannedSet } from '../../editor/model';
import { percentText, readPercent, weightText } from '../../editor/percent';
import type { WeightUnit } from '../../prefs/appPrefs';
import { t } from '../../text/text';

/** Sets planned as a percentage of a one-rep max, with what the server says they come to. */

type Percented = Pick<LiveExercise, 'exercise_id' | 'percent_load'>;
type Planned = Pick<LiveSet, 'planned'>;

const targetOf = ({ planned }: Planned) =>
  readPercent((planned as PlannedSet | null | undefined)?.percent);

/** The other exercise the maximum is of; null where it is the exercise's own. */
export const maxOfOther = ({ exercise_id, percent_load: load }: Percented): string | null =>
  !load || load.max_of === exercise_id ? null : (load.max_of_name ?? t('another exercise'));

/** The plan gives the load itself: nothing is carried over from the set before. */
export function hasPlannedLoad({ percent_load: load }: Percented, line: Planned): boolean {
  const target = targetOf(line);
  return target !== null && !!load && weightText(load, [target], 'kg') !== null;
}

/** `75% · 90 kg`, `75% of Back Squat · 90 kg`; `75% 1RM` while the maximum is not known. */
export function setPercentText(exercise: Percented, line: Planned, unit: WeightUnit) {
  const target = targetOf(line);
  if (target === null) return null;
  const weight = weightText(exercise.percent_load ?? undefined, [target], unit);
  return percentText([target], weight, maxOfOther(exercise));
}
