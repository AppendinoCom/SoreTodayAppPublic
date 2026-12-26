import type { LiveExercise } from '../../api/types';

/** A load picked from a list, such as a band of the gym trained at. */
export type ChoiceOption = NonNullable<LiveExercise['choices']>[number];

/** The value a set was logged with, by its name now or one it had before. */
export function choiceNamed(
  values: readonly ChoiceOption[],
  label: string,
): ChoiceOption | undefined {
  const wanted = label.trim().toLowerCase();
  return values.find(({ label: now, aka }) =>
    [now, ...aka].some((name) => name.trim().toLowerCase() === wanted),
  );
}
