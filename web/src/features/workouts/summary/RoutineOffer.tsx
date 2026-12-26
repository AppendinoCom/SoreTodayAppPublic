import { ListPlus } from 'lucide-react';
import { useState } from 'react';
import { AskDialog } from '../../../ui/AskDialog';
import { TextField } from '../../../ui/Fields';
import { NoticeLine } from '../../../ui/NoticeLine';
import { ROUTINE_OFFER, type RoutineOfferState } from './useRoutineOffer';
import { t } from '../../../text/text';

const WHY = {
  save: t('This workout is not one of your routines yet.'),
  update: t('You trained it differently than the routine says.'),
} as const;

/** Right after a workout outside a program: whether to keep it as it was trained. */
export function RoutineOffer({
  routine,
  offer,
  justFinished,
  name,
}: {
  routine: RoutineOfferState;
  offer: 'save' | 'update' | null;
  /** Later on the offer stays in the menu alone. */
  justFinished: boolean;
  name: string;
}) {
  if (offer === null) return null;
  return (
    <>
      {justFinished && (
        <NoticeLine
          ruled
          icon={ListPlus}
          className="mb-4"
          data-testid="routine-offer"
          actions={
            <button
              type="button"
              className="btn btn-secondary btn-sm"
              disabled={routine.busy}
              onClick={() => routine.take(offer)}
            >
              {ROUTINE_OFFER[offer]}
            </button>
          }
        >
          {WHY[offer]}
        </NoticeLine>
      )}
      {routine.naming && <NameDialog suggested={name} routine={routine} />}
    </>
  );
}

function NameDialog({ suggested, routine }: { suggested: string; routine: RoutineOfferState }) {
  const [name, setName] = useState(suggested);
  const typed = name.trim();
  return (
    <AskDialog
      title={t('Save as routine')}
      confirm={t('Save')}
      ready={typed !== '' && !routine.busy}
      onConfirm={() => routine.save(typed)}
      onClose={routine.close}
    >
      <TextField
        label={t('Routine name')}
        autoFocus
        maxLength={200}
        placeholder={t('e.g. Upper body')}
        value={name}
        onChange={(event) => setName(event.target.value)}
      />
    </AskDialog>
  );
}
