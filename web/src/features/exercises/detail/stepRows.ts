import type { ExerciseProgress } from '../../../api/types';

export type Steps = NonNullable<ExerciseProgress['list_records']>['steps'];

/** Where a workout stands in the drawing, both from its top left corner, in percent. */
export interface StepAt {
  left: number;
  top: number;
  /** Its line comes from above, so its reps stand below it. */
  isStepDown: boolean;
  point: Steps['points'][number];
}

export interface StepRows {
  /** The values worth a row, the hardest first. */
  rows: Steps['values'];
  dots: StepAt[];
  /** The line through the dots: across at the last value, then up or down to the next. */
  line: string;
}

/** Room left and right of the first and last dot. */
const INSET = 4;

/**
 * The hardest value of each workout as steps on its list (the app's `ChoiceStepChart`): from one
 * value below the easiest used to one above the hardest, so a long list keeps to what matters.
 */
export function stepRows({ values, points }: Steps): StepRows {
  const used = points.map((point) => point.value);
  const low = Math.max(0, Math.min(...used) - 1);
  const high = Math.min(values.length - 1, Math.max(...used) + 1);
  const rows = values.slice(low, high + 1).toReversed();
  const across = (index: number) =>
    points.length === 1 ? 50 : INSET + (index * (100 - 2 * INSET)) / (points.length - 1);
  const dots = points.map((point, index) => ({
    point,
    left: across(index),
    top: ((high - point.value + 0.5) / rows.length) * 100,
    isStepDown: point.value < (points[index - 1]?.value ?? point.value),
  }));
  const line = dots.map(
    ({ left, top }, index) => `${index === 0 ? 'M' : 'H'}${left} ${index === 0 ? top : `V${top}`}`,
  );
  return { rows, dots, line: line.join(' ') };
}
