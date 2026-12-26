import type { ExerciseRow } from '../../api/types';
import {
  exerciseIndex,
  findExercises,
  type ExerciseFilter,
  type ExerciseIndex,
  type Lacks,
  type Listed,
} from '../../catalog/exerciseIndex';
import { UNKNOWN_EXERCISE } from '../../catalog/exerciseName';
import { formatClock, formatDay, formatMonthDay, formatNumber } from '../../lib/format';
import { formatWeightOf } from '../../prefs/appPrefs';
import { shownWeight } from '../../stats/metrics';
import { dayOf } from '../../stats/moment';
import type { OpensOf } from '../../stats/opens';
import { distanceText, type Units } from '../../stats/words';
import { t } from '../../text/text';
import { countOfReps } from '../../text/counts';

/** What of the page's filter is not the catalogue's own: whether only the gym's are shown. */
export interface PageFilter extends Omit<ExerciseFilter, 'lacks'> {
  inGym: boolean;
}

export const NO_PAGE_FILTER: PageFilter = {
  ...{ query: '', muscles: [], equipment: [], scope: 'all' },
  inGym: false,
};

/** Whether something is looked for; the gym is where they train, not something looked for. */
export const isFiltered = ({ query, muscles, equipment, scope }: PageFilter): boolean =>
  query.trim() !== '' || muscles.length > 0 || equipment.length > 0 || scope !== 'all';

export const catalogFilter = (
  { inGym, ...filter }: PageFilter,
  lacks: Lacks | null,
): ExerciseFilter => ({ ...filter, lacks: inGym ? lacks : null });

/**
 * The trained exercises that pass, an archived one or one the catalogue does not hold included:
 * their history is there to be read.
 */
export function trainedExercises(
  rows: readonly ExerciseRow[],
  byId: ReadonlyMap<string, Listed>,
  filter: ExerciseFilter,
): ExerciseRow[] {
  const listed = rows.map((row): Listed => {
    const known = byId.get(row.exercise_id);
    return {
      id: row.exercise_id,
      name: row.name ?? UNKNOWN_EXERCISE,
      primary_muscles: known?.primary_muscles ?? row.muscles,
      equipment: known?.equipment ?? [],
      source: known?.source ?? 'program',
      library_id: known?.library_id ?? null,
      is_archived: false,
    };
  });
  const index = exerciseIndex(listed, new Set(listed.map(({ id }) => id)));
  const found = new Set(findExercises(index, filter).map(({ id }) => id));
  return rows.filter((row) => found.has(row.exercise_id));
}

/** What is found beyond the trained ones: the lifter's own first when something is looked for. */
export function otherExercises<T extends Listed>(
  index: ExerciseIndex<T>,
  filter: ExerciseFilter,
): T[] {
  const others = findExercises(index, filter).filter(({ id }) => !index.used.has(id));
  if (filter.query.trim() === '') return others;
  const isOwn = ({ source }: T) => source === 'own';
  return [...others.filter(isOwn), ...others.filter((each) => !isOwn(each))];
}

/** The best set in words: "35 kg × 10", "15 reps", "10 km" or "0:45". */
export function topSetText(row: Pick<ExerciseRow, 'top' | 'is_cardio'>, units: Units) {
  const { top } = row;
  if (top === null) return null;
  if (row.is_cardio && top.meters !== null) return distanceText(top.meters, units.distance);
  if (top.weight !== null) {
    const weight = formatWeightOf(top.weight, units.weight);
    return top.reps === null ? weight : `${weight} × ${top.reps}`;
  }
  if (top.reps !== null) return countOfReps(top.reps);
  return top.seconds === null ? null : formatClock(top.seconds);
}

/** What the best sets are in the order of: the weight, else reps, distance or time. */
export const topSetRank = ({ top }: Pick<ExerciseRow, 'top'>): number | null =>
  top && (top.weight ?? top.reps ?? top.meters ?? top.seconds);

interface SessionMeasure {
  name: string;
  shown: (value: number, units: Units) => number;
  format: (value: number, units: Units) => string;
}

const inWeight: Omit<SessionMeasure, 'name'> = {
  shown: (value, units) => shownWeight(value, units.weight),
  format: (value, units) => `${formatNumber(value)} ${units.weight}`,
};

const SESSION_MEASURES: Record<ExerciseRow['measure'], SessionMeasure> = {
  oneRepMax: { name: t('Est. 1RM'), ...inWeight },
  weight: { name: t('Heaviest set'), ...inWeight },
  reps: {
    name: t('Most reps'),
    shown: (value) => value,
    format: (value) => countOfReps(value),
  },
  seconds: { name: t('Time'), shown: (value) => value, format: (value) => formatClock(value) },
  meters: {
    name: t('Distance'),
    shown: (value) => value,
    format: (value, units) => distanceText(value, units.distance),
  },
};

/** The sessions of an exercise as the marks of its small chart; each opens its workout. */
export function sessionPoints(
  { measure, series }: Pick<ExerciseRow, 'measure' | 'series'>,
  units: Units,
  opens: Pick<OpensOf, 'workout'>,
) {
  const { name, shown, format } = SESSION_MEASURES[measure];
  return {
    name,
    points: series.map(({ at, workout_id: id, value }) => ({
      value: shown(value, units),
      title: formatDay(dayOf(at)),
      label: formatMonthDay(dayOf(at)),
      opens: opens.workout(id),
    })),
    format: (value: number) => format(value, units),
  };
}
