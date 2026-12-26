import type { Routine, RoutineFolder } from '../api/types';
import { formatMonthDay } from '../lib/format';
import { routineText } from '../text/planTexts';
import { t } from '../text/text';

export interface RoutineChoice {
  value: string;
  label: string;
}

const counted = (labels: string[]) => {
  const counts = new Map<string, number>();
  for (const label of labels) counts.set(label, (counts.get(label) ?? 0) + 1);
  return counts;
};

/**
 * The routines as a picker lists them: a name that repeats gets its folder, and one that still
 * repeats (both in the same folder, or in none) the day it was added, so two routines of the
 * same name, such as one added from a shared link, never look the same.
 */
export function routineChoices(
  routines: readonly Routine[],
  folders: readonly RoutineFolder[],
): RoutineChoice[] {
  const folderName = new Map(folders.map((folder) => [folder.id, folder.name]));
  const names = counted(routines.map((routine) => routine.name));
  const withFolder = routines.map((routine) =>
    (names.get(routine.name) ?? 0) > 1
      ? `${routineText(routine.name)} · ${folderName.get(routine.folder_id ?? '') ?? t('No folder')}`
      : routineText(routine.name),
  );
  const labels = counted(withFolder);
  return routines.map((routine, index) => {
    const label = withFolder[index] ?? routineText(routine.name);
    return {
      value: routine.id,
      label:
        (labels.get(label) ?? 0) > 1
          ? t('{label} · added {day}', {
              label,
              day: formatMonthDay(routine.created_at.slice(0, 10)),
            })
          : label,
    };
  });
}
