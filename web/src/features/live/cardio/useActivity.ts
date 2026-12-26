import type { LiveExercise } from '../../../api/types';
import { useExerciseCatalog } from '../../../catalog/useExerciseCatalog';
import type { CardioActivity } from '../../../cardio/types';
import { useActivityFor } from '../../../cardio/useActivityFor';
import { t } from '../../../text/text';

/** What any activity is measured by, while the catalogue cannot be read. */
const ANY: CardioActivity = {
  ...{ id: 'other', name: t('Other'), exercise_id: '', planned_as: { type: 'other' } },
  ...{
    equipment: [],
    after_lifting: false,
    has_distance: true,
    has_stroke: false,
    pace_style: 'perDistance',
  },
  metrics: ['heartRate', 'calories'],
};

/** The way an exercise is done as cardio. */
export function useActivity({ exercise_id }: LiveExercise): CardioActivity {
  const activityFor = useActivityFor(useExerciseCatalog());
  return activityFor({ exercise_id, sets: [] }) ?? ANY;
}
