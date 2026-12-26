import { useState } from 'react';
import { TextField } from '../../ui/Fields';
import { Modal } from '../../ui/Overlay';
import { t } from '../../text/text';

/** Changes one logged value of a day. */
export function ValueDialog({
  title,
  label,
  value,
  isValid,
  isBusy,
  onSave,
  onClose,
}: {
  title: string;
  label: string;
  value: string;
  isValid: (typed: string) => boolean;
  isBusy: boolean;
  onSave: (typed: number) => void;
  onClose: () => void;
}) {
  const [typed, setTyped] = useState(value);
  return (
    <Modal open title={title} onClose={onClose}>
      <form
        className="space-y-4"
        onSubmit={(event) => {
          event.preventDefault();
          if (isValid(typed)) onSave(Number(typed));
        }}
      >
        <TextField
          label={label}
          type="number"
          step="any"
          min="0"
          autoFocus
          value={typed}
          onChange={(event) => setTyped(event.target.value)}
        />
        <div className="flex justify-end gap-2">
          <button type="button" className="btn btn-secondary" onClick={onClose}>
            {t('Cancel')}
          </button>
          <button type="submit" className="btn btn-primary" disabled={!isValid(typed) || isBusy}>
            {isBusy ? t('Saving…') : t('Save')}
          </button>
        </div>
      </form>
    </Modal>
  );
}
