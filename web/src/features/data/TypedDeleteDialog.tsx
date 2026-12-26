import { useState, type ReactNode } from 'react';
import { TextField } from '../../ui/Fields';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

const WORD = 'DELETE';

interface TypedDeleteDialogProps {
  title: string;
  /** What will be gone, and what stays. */
  children: ReactNode;
  confirmLabel: string;
  pending: boolean;
  onClose: () => void;
  onDelete: () => void;
}

/** Asks for the word before something is deleted for good; mounted while open. */
export function TypedDeleteDialog(props: TypedDeleteDialogProps) {
  const { title, children, confirmLabel, pending, onClose, onDelete } = props;
  const [typed, setTyped] = useState('');
  const isSure = typed.trim() === WORD && !pending;
  return (
    <Modal
      open
      title={title}
      subtitle={t('This cannot be undone.')}
      onClose={() => !pending && onClose()}
      footer={
        <>
          <button type="button" className="btn btn-secondary" disabled={pending} onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="button" className="btn btn-danger" disabled={!isSure} onClick={onDelete}>
            {pending ? t('Deleting…') : confirmLabel}
          </button>
        </>
      }
    >
      <form
        className="space-y-3 text-sm"
        onSubmit={(event) => {
          event.preventDefault();
          if (isSure) onDelete();
        }}
      >
        <div className="space-y-2 text-mu">{children}</div>
        <TextField
          label={t('Type {word} to confirm', { word: WORD })}
          autoFocus
          autoComplete="off"
          placeholder={WORD}
          value={typed}
          onChange={(event) => setTyped(event.target.value)}
        />
      </form>
    </Modal>
  );
}
