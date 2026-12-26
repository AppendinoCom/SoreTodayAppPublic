import type { LiveExercise, LiveSet, LiveWorkout } from '../../api/types';
import { currentLine, isExtension, isSettled, isWarmup, samePlace, type SetPlace } from '../types';
import { t } from '../../text/text';

/** The sets of an exercise in their groups, and which of them the lifter may add to. */

export interface SetSection {
  id: 'warmup' | 'working' | 'extension';
  title: string;
  lines: LiveSet[];
}

const TITLE: Record<string, string> = {
  drop: t('Drop sets'),
  partial: t('Partials'),
  hold: t('Static hold'),
  myoRep: t('Myo-reps'),
};

const extensionTitle = (lines: readonly LiveSet[]): string => {
  const [first] = lines;
  return first && lines.every((line) => line.type === first.type)
    ? (TITLE[first.type] ?? t('Extra sets'))
    : t('Set extensions');
};

export function sectionsOf(lines: readonly LiveSet[]): SetSection[] {
  const extensions = lines.filter(isExtension);
  const sections: SetSection[] = [
    { id: 'warmup', title: t('Warm-up'), lines: lines.filter(isWarmup) },
    {
      id: 'working',
      title: t('Working sets'),
      lines: lines.filter((line) => !isWarmup(line) && !isExtension(line)),
    },
    { id: 'extension', title: extensionTitle(extensions), lines: extensions },
  ];
  return sections.filter((section) => section.lines.length > 0);
}

/**
 * The kind of set that may be added to a group, null for none (the app's `SetSectionHead`): what
 * the lifter put together is theirs to change, working sets of a program when the setting allows
 * it, extensions when the plan itself does.
 */
export function addableType(
  exercise: LiveExercise,
  section: SetSection,
  workout: Pick<LiveWorkout, 'is_free'>,
  allowExtraSets: boolean,
): LiveSet['type'] | null {
  const type = section.lines.at(-1)!.type;
  const isOwn = workout.is_free ? exercise.slot !== null : exercise.slot_id === null;
  if (isOwn) return type;
  if (section.id === 'extension')
    return section.lines.findLast((line) => line.planned?.allowExtraSets === true)?.type ?? null;
  return section.id === 'working' && allowExtraSets ? type : null;
}

export interface SetAddress {
  exercise: LiveExercise;
  line: LiveSet;
}

/** The set to go on with after one was logged: the next open one here, else of what is left. */
export function setAfter(
  exercises: readonly LiveExercise[],
  exercise: LiveExercise,
  place: SetPlace,
): SetAddress | null {
  const at = exercise.lines.findIndex((line) => samePlace(line, place));
  const open = (line: LiveSet) => line.logged === null && !samePlace(line, place);
  // A warm-up left out stays behind: only a set that counts is gone back to.
  const here =
    exercise.lines.slice(at + 1).find(open) ??
    exercise.lines.find((line) => open(line) && !isWarmup(line));
  if (here) return { exercise, line: here };
  const from = exercises.findIndex((other) => other.key === exercise.key);
  const others = [...exercises.slice(from + 1), ...exercises.slice(0, Math.max(0, from))];
  for (const other of others) {
    if (isSettled(other)) continue;
    const line = currentLine(other);
    if (line) return { exercise: other, line };
  }
  return null;
}
