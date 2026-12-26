import type { ManyGroup } from '../ui/MultiSelect';
import {
  findExercises,
  type ExerciseFilter,
  type ExerciseIndex,
  type Listed,
} from './exerciseIndex';
import { byBody, canonicalMuscle, MUSCLES_BY_REGION } from './muscles';
import { equipmentWord, muscleWord, regionWord } from './shownWords';
import { t } from '../text/text';

/** The words of the muscle and equipment filters, with how many exercises each would leave. */

const SHOWN_NAMES = 2;

/** "Chest, Side delts" head to toe, or "3 muscles" once the names would not fit. */
export const musclesText = (muscles: readonly string[]): string =>
  muscles.length > SHOWN_NAMES
    ? t('{count, plural, one{{count} muscle} other{{count} muscles}}', { count: muscles.length })
    : [...muscles].sort(byBody).map(muscleWord).join(', ');

export const equipmentText = (equipment: readonly string[]): string =>
  equipment.length > SHOWN_NAMES
    ? t('{count, plural, one{{count} kind of equipment} other{{count} kinds of equipment}}', {
        count: equipment.length,
      })
    : equipment.map(equipmentWord).join(', ');

export { muscleWord };

/** What only some of them have is offered; what is picked stays, to be taken back. */
function offered(
  values: readonly string[],
  picked: readonly string[],
  countOf: (value: string) => number,
  labelOf: (value: string) => string,
) {
  return values
    .map((value) => ({ value, label: labelOf(value), count: countOf(value) }))
    .filter(({ value, count }) => count > 0 || picked.includes(value));
}

/** The muscles by region; each count is what the muscle alone finds with the other filters. */
export function muscleGroups(index: ExerciseIndex<Listed>, filter: ExerciseFilter): ManyGroup[] {
  const known = new Set(MUSCLES_BY_REGION.flatMap(({ muscles }) => muscles));
  const others = new Set(
    index.entries
      .flatMap(({ exercise }) => exercise.primary_muscles.map(canonicalMuscle))
      .filter((muscle) => muscle !== '' && !known.has(muscle)),
  );
  const countOf = (muscle: string) => findExercises(index, { ...filter, muscles: [muscle] }).length;
  return MUSCLES_BY_REGION.map(({ region, muscles }) => ({
    title: regionWord(region),
    options: offered(
      region === 'Other' ? [...muscles, ...others] : muscles,
      ...([filter.muscles, countOf, muscleWord] as const),
    ),
  })).filter(({ options }) => options.length > 0);
}

export function equipmentGroups(index: ExerciseIndex<Listed>, filter: ExerciseFilter): ManyGroup[] {
  const all = new Set(index.entries.flatMap(({ exercise }) => exercise.equipment));
  const countOf = (item: string) => findExercises(index, { ...filter, equipment: [item] }).length;
  const values = [...all, ...filter.equipment.filter((item) => !all.has(item))];
  return [
    {
      options: offered(
        values.sort((a, b) => equipmentWord(a).localeCompare(equipmentWord(b))),
        ...([filter.equipment, countOf, equipmentWord] as const),
      ),
    },
  ];
}
