import type { LiveExercise } from '../../../api/types';
import { useLivePage } from '../livePageContext';
import { EditSetsDrawer } from './EditSetsDrawer';
import { SwapDrawer } from './SwapDrawer';

/** What changes the plan of an exercise in the middle of the workout. */
export function PlanDrawers({
  kind,
  exercise,
  onClose,
}: {
  kind: 'swap' | 'sets';
  exercise: LiveExercise;
  onClose: () => void;
}) {
  const { training, choose } = useLivePage();
  const { slot } = exercise;
  if (slot === null) return null;
  if (kind === 'sets')
    return (
      <EditSetsDrawer
        exercise={{ ...exercise, slot }}
        onSave={(edited, lasting) => {
          training.editSlot(exercise, edited, lasting);
          onClose();
        }}
        onClose={onClose}
      />
    );
  return (
    <SwapDrawer
      exercise={exercise}
      onSwap={(picked, lasting) => {
        choose(training.swap(exercise, picked, lasting));
        onClose();
      }}
      onClose={onClose}
    />
  );
}
