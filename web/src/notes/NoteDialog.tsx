import { useState } from 'react';
import { AskDialog } from '../ui/AskDialog';
import { TextAreaField } from '../ui/Fields';
import { t } from '../text/text';

/** Writes a note, or rewrites one. */
export function NoteDialog({
  title,
  label = t('Note'),
  hint,
  initial = '',
  blank = false,
  onSave,
  onClose,
}: {
  title: string;
  label?: string;
  hint: string;
  initial?: string;
  /** Whether an empty note may be saved, which takes it off. */
  blank?: boolean;
  onSave: (text: string) => void;
  onClose: () => void;
}) {
  const [typed, setTyped] = useState(initial);
  const text = typed.trim();
  return (
    <AskDialog
      title={title}
      confirm={t('Save')}
      ready={text !== initial && (blank || text !== '')}
      onConfirm={() => onSave(text)}
      onClose={onClose}
    >
      <TextAreaField
        autoFocus
        label={label}
        placeholder={hint}
        rows={4}
        maxLength={5000}
        value={typed}
        onChange={(event) => setTyped(event.target.value)}
        onKeyDown={(event) => {
          if (event.key === 'Enter' && (event.metaKey || event.ctrlKey))
            event.currentTarget.form?.requestSubmit();
        }}
      />
    </AskDialog>
  );
}
