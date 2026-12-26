import { useState } from 'react';
import type { LiveExercise } from '../../../api/types';
import type { SlotDocument } from '../../../editor/model';
import { SlotEditor } from '../../../editor/SlotEditor';
import { jsonEqual } from '../../../lib/json';
import { EffortFor } from '../../../prefs/EffortShown';
import { Segmented } from '../../../ui/Segmented';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

type Reach = 'today' | 'lasting';

const LASTING = {
  routine: t('Today and the routine'),
  program: t('Today and later workouts'),
};

interface EditSetsDrawerProps {
  exercise: LiveExercise & { slot: NonNullable<LiveExercise['slot']> };
  onSave: (slot: SlotDocument, lasting: boolean) => void;
  onClose: () => void;
}

/** How the exercise is planned: its sets, effort and rest, for today or for later workouts too. */
export function EditSetsDrawer({ exercise, onSave, onClose }: EditSetsDrawerProps) {
  const { workout } = useLivePage();
  const { lasting } = exercise;
  const [slot, setSlot] = useState<SlotDocument>(exercise.slot);
  const [reach, setReach] = useState<Reach>('today');
  const isChanged = !jsonEqual(slot, exercise.slot);
  const footer = (
    <>
      {lasting !== null && (
        <div className="mr-auto max-lg:w-full">
          <Segmented
            options={[
              { value: 'today', label: t('Today only') },
              { value: 'lasting', label: LASTING[lasting] },
            ]}
            value={reach}
            onChange={setReach}
          />
        </div>
      )}
      <button
        type="button"
        className="btn btn-primary max-lg:w-full"
        disabled={!isChanged}
        onClick={() => onSave(slot, reach === 'lasting' && lasting !== null)}
      >
        {t('Save')}
      </button>
      {lasting === 'program' && reach === 'lasting' && (
        <p className="basis-full text-xs text-mu">
          {t(
            'Later weeks keep their own planned sets. A changed RIR target moves by the same step in each week; other changes apply where a week planned the same as today.',
          )}
        </p>
      )}
    </>
  );
  return (
    <EffortFor own={workout.effort}>
      <SlotEditor
        open
        slot={slot}
        exerciseName={exercise.name ?? t('Exercise')}
        whole={{ what: lasting === 'program' ? 'day' : 'routine', rule: null }}
        subtitle={t('What is logged stays as it is')}
        footer={footer}
        onClose={onClose}
        onChange={setSlot}
        onLateChange={(_, change) => setSlot(change)}
      />
    </EffortFor>
  );
}
