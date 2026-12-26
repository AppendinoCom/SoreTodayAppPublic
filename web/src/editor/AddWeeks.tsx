import { Plus } from 'lucide-react';
import { useState } from 'react';
import { TextField } from '../ui/Fields';
import { Modal } from '../ui/Overlay';
import { countIn } from './counts';
import { unitsName, type PlanUnit } from './planUnit';
import { t } from '../text/text';

/** The app takes a program of up to a year. */
const MOST = 52;

function AddWeeksDialog({
  first,
  unit,
  onAdd,
  onClose,
}: {
  unit: PlanUnit;
  /** The program has no weeks yet. */
  first: boolean;
  onAdd: (count: number) => void;
  onClose: () => void;
}) {
  const addText = t('Add {unit, select, Cycle{cycles} other{weeks}}', { unit });
  const [typed, setTyped] = useState('4');
  const count = countIn(typed, first ? 2 : 1, MOST);
  const add = () => {
    if (count === null) return;
    onAdd(count);
    onClose();
  };
  return (
    <Modal
      open
      title={first ? t('Plan by {unit, select, Cycle{cycles} other{weeks}}', { unit }) : addText}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="button" className="btn btn-primary" disabled={count === null} onClick={add}>
            {addText}
          </button>
        </>
      }
    >
      <form
        onSubmit={(event) => {
          event.preventDefault();
          add();
        }}
      >
        <TextField
          label={unitsName(unit)}
          type="number"
          autoFocus
          min={first ? 2 : 1}
          max={MOST}
          hint={first ? t('All alike at first; what you change in one stays in it.') : undefined}
          value={typed}
          onChange={(event) => setTyped(event.target.value)}
        />
      </form>
    </Modal>
  );
}

/** Adds a week at the end, or as many as are asked for; the first ones always by their number. */
export function AddWeeks({
  weekCount,
  unit,
  onAdd,
  className,
}: {
  weekCount: number;
  unit: PlanUnit;
  onAdd: (count: number) => void;
  className: string;
}) {
  const [asking, setAsking] = useState(false);
  return (
    <>
      {weekCount > 0 && (
        <button type="button" className={className} onClick={() => onAdd(1)}>
          <Plus size={14} /> {t('Add {unit, select, Cycle{cycle} other{week}}', { unit })}
        </button>
      )}
      <button type="button" className={className} onClick={() => setAsking(true)}>
        {weekCount === 0 && <Plus size={14} />}
        {weekCount === 0
          ? t('Plan by {unit, select, Cycle{cycles} other{weeks}}', { unit })
          : t('Add several')}
      </button>
      {asking && (
        <AddWeeksDialog
          first={weekCount === 0}
          unit={unit}
          onAdd={onAdd}
          onClose={() => setAsking(false)}
        />
      )}
    </>
  );
}
