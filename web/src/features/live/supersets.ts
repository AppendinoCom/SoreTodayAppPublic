import type { LiveExercise } from '../../api/types';
import { t } from '../../text/text';

/** The groups of exercises done in turn, in the order they come. */
function groupsOf(exercises: readonly LiveExercise[]): string[] {
  const all = exercises.flatMap((each) =>
    each.slot?.superset ? [String(each.slot.superset)] : [],
  );
  return [...new Set(all)].filter((group) => all.filter((each) => each === group).length > 1);
}

/** "Superset A1": the group and the place in it; null outside one. */
export function supersetName(
  exercises: readonly LiveExercise[],
  exercise: LiveExercise,
): string | null {
  const own = exercise.slot?.superset;
  const at = own ? groupsOf(exercises).indexOf(String(own)) : -1;
  if (at < 0) return null;
  const members = exercises.filter((each) => each.slot?.superset === own);
  const place = members.findIndex((each) => each.key === exercise.key) + 1;
  return t('Superset {place}', { place: `${String.fromCharCode(65 + at)}${place}` });
}
