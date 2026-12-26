import { Redo2, Undo2 } from 'lucide-react';
import { t } from '../text/text';

/** What the header of the narrow editors needs of the draft's history. */
export interface Steps {
  /** What Undo would take back; null when there is nothing. */
  undoLabel: string | null;
  /** What Redo would do again; null when there is nothing. */
  redoLabel: string | null;
  undo: () => void;
  redo: () => void;
}

/** Undo and Redo of the narrow editors, where there is no keyboard for them. */
export function UndoRedo({ steps }: { steps: Steps }) {
  const { undoLabel, redoLabel, undo, redo } = steps;
  return (
    <>
      <button
        type="button"
        className="btn btn-secondary"
        disabled={undoLabel === null}
        aria-label={undoLabel ? t('Undo: {change}', { change: undoLabel }) : t('Undo')}
        title={undoLabel ? t('Undo: {change}', { change: undoLabel }) : undefined}
        onClick={undo}
      >
        <Undo2 size={15} /> <span className="max-sm:hidden">{t('Undo')}</span>
      </button>
      <button
        type="button"
        className="btn btn-secondary"
        disabled={redoLabel === null}
        aria-label={redoLabel ? t('Redo: {change}', { change: redoLabel }) : t('Redo')}
        title={redoLabel ? t('Redo: {change}', { change: redoLabel }) : undefined}
        onClick={redo}
      >
        <Redo2 size={15} />
      </button>
    </>
  );
}
