import { usePreferences } from './PreferencesProvider';
import { t } from '../text/text';

/** How often the Smart workout offers an exercise; without a mark it decides itself. */
export type ExerciseMark = 'favorite' | 'less' | 'never';

const PREFIX = 'exercisePreference.';

/** The marks as the training profile of the app names them, in its order. */
export const EXERCISE_MARKS: readonly { mark: ExerciseMark; label: string }[] = [
  { mark: 'favorite', label: t('Favourite') },
  { mark: 'less', label: t('Less often') },
  { mark: 'never', label: t('Never') },
];

export const NO_MARK = t('No preference');

const markOf = (value: unknown): ExerciseMark | null =>
  EXERCISE_MARKS.find(({ mark }) => mark === value)?.mark ?? null;

export const markLabel = (mark: ExerciseMark | null): string =>
  EXERCISE_MARKS.find((each) => each.mark === mark)?.label ?? NO_MARK;

/** The marked exercises in the settings, by their ids; what is no mark is left out. */
export function exerciseMarks(settings: Readonly<Record<string, unknown>>) {
  const marks = new Map<string, ExerciseMark>();
  for (const [key, value] of Object.entries(settings)) {
    const mark = markOf(value);
    if (key.startsWith(PREFIX) && mark !== null) marks.set(key.slice(PREFIX.length), mark);
  }
  return marks;
}

/** The marks of the lifter's exercises, kept in the settings as the app keeps them. */
export function useExerciseMarks() {
  const { raw, update } = usePreferences();
  return {
    marks: exerciseMarks(raw),
    setMark: (exerciseId: string, mark: ExerciseMark | null) =>
      update({ [`${PREFIX}${exerciseId}`]: mark }),
  };
}
