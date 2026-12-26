import { useExerciseCatalog } from '../catalog/useExerciseCatalog';
import type { SlotDocument } from './model';
import { maxExerciseOf } from './percent';
import { useSlotLoad } from './PercentLoads';
import { t } from '../text/text';

/** The choice that opens the library in place of naming an exercise. */
export const ANOTHER = '+';

/** Whose maximum the percentages of a slot count from: what to pick from, and what is known of it. */
export function usePercentMax(slot: SlotDocument) {
  const { nameOf } = useExerciseCatalog();
  const { about } = useSlotLoad(slot);
  const value = maxExerciseOf(slot);
  const known = [...new Set([slot.exercise ?? '', value])];
  return {
    value,
    options: [
      ...known.map((id) => [id, nameOf(id)] as const),
      [ANOTHER, t('Another exercise…')] as const,
    ],
    about,
  };
}
