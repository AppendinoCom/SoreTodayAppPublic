import { ArrowDown, ArrowUp } from 'lucide-react';
import { useState } from 'react';
import type { LiveExercise } from '../../api/types';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

function swapped<T>(list: readonly T[], at: number, step: 1 | -1): T[] {
  const next = [...list];
  [next[at], next[at + step]] = [next[at + step]!, next[at]!];
  return next;
}

/** Puts the exercises of the workout in another order, for today only. */
export function OrderDialog({
  exercises,
  onOrder,
  onClose,
}: {
  exercises: readonly LiveExercise[];
  onOrder: (places: string[]) => void;
  onClose: () => void;
}) {
  const [order, setOrder] = useState(exercises);
  const move = (at: number, step: 1 | -1, name: string) => (
    <button
      type="button"
      className="btn btn-ghost btn-icon"
      aria-label={step < 0 ? t('Move {name} up', { name }) : t('Move {name} down', { name })}
      disabled={at + step < 0 || at + step >= order.length}
      onClick={() => setOrder((now) => swapped(now, at, step))}
    >
      {step < 0 ? <ArrowUp size={16} /> : <ArrowDown size={16} />}
    </button>
  );
  return (
    <Modal
      open
      title={t('Reorder exercises')}
      onClose={onClose}
      footer={
        <>
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button
            type="button"
            className="btn btn-primary"
            onClick={() => {
              onOrder(order.map((each) => each.place));
              onClose();
            }}
          >
            {t('Done')}
          </button>
        </>
      }
    >
      <ol className="-my-2 divide-y divide-line">
        {order.map((exercise, at) => {
          const name = exercise.name ?? t('Exercise');
          return (
            <li key={exercise.key} className="flex items-center gap-2 py-1">
              <span className="w-5 text-right text-[13px] tabular-nums text-mu">{at + 1}</span>
              <span className="min-w-0 flex-1 truncate text-sm">{name}</span>
              {move(at, -1, name)}
              {move(at, 1, name)}
            </li>
          );
        })}
      </ol>
    </Modal>
  );
}
