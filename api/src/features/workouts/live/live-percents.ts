import type { WeightGrid } from '../../../engine/loads/weight-grid.js';
import type { GymHere, LoadedExercise } from '../../../engine/loads/gym-loads.js';
import { planLoadOf, plannedPercents } from '../../../engine/loads/plan-loads.js';
import { gridOf } from '../../../engine/tips/sheet-tips.js';
import type { TipSettings } from '../../../engine/tips/tip-settings.js';
import { percentMaxIdOf, percentMaxOf } from '../../../engine/workout/percent-sheet.js';
import type { SheetExercise } from '../../../engine/workout/sheet-types.js';
import type { Past } from './live-past.js';
import type { LiveExercise } from './live.schemas.js';

/** What the percentages planned for an exercise of a workout come to (`sheetPercentLoad`). */
export interface ExercisePercents {
  /** The one-rep max they count from; null while it is not known, or tells no weight. */
  max: number | null;
  grid: WeightGrid;
  view: NonNullable<LiveExercise['percent_load']>;
}

interface PercentsOf {
  sheet: SheetExercise;
  exercise: LoadedExercise | null;
  inputMode: string;
  settings: TipSettings;
  gym: GymHere | null;
  /** The past of the exercise the percentages count from. */
  pastOf: (place: { exerciseId: string; slotId: string | null }) => Past;
  nameOf: (exerciseId: string) => string | null;
  /** When the workout started: the maximum of that day, also in a finished workout. */
  at: Date;
}

/** Null for an exercise whose plan has no percentages, or whose load is no weight here. */
export function percentsOf(of: PercentsOf): ExercisePercents | null {
  const { sheet, inputMode, settings, gym } = of;
  const maxId = percentMaxIdOf(sheet);
  if (maxId === null || sheet.slot === null || inputMode !== 'numeric') return null;
  const exercise = of.exercise ?? { name: '', equipment: [] };
  const { all: sessions, resetAt } = of.pastOf({ exerciseId: maxId, slotId: null });
  const max = percentMaxOf(exercise.equipment, { sessions, resetAt }, of.at);
  const grid = gridOf({ exercise, inputMode, settings, gym });
  const planned = plannedPercents([{ ...sheet.slot, exercise: sheet.exerciseId }]);
  const percents = planned.flatMap((each) => each.percents);
  return {
    ...{ max, grid },
    view: {
      ...planLoadOf(
        { exerciseId: sheet.exerciseId, maxOf: maxId, percents },
        max,
        exercise,
        () => grid,
      ),
      max_of_name: of.nameOf(maxId),
    },
  };
}
