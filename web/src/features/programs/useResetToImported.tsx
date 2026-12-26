import { useMemo, useState, type ReactNode } from 'react';
import type { ProgramDocument } from '../../editor/model';
import type { Trained } from '../../editor/trained';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { importedVersionOf } from './importedVersion';
import type { ProgramSource } from './useProgramEditor';
import { t } from '../../text/text';

export interface ResetToImported {
  /** Asks first; undefined where the log is in the way. */
  ask: (() => void) | undefined;
  blocked: string | null;
}

/** Going back to the version the program was brought in as: an edit like any other, saved later. */
export function useResetToImported(
  { history, query, setDayId }: ProgramSource,
  draft: ProgramDocument,
  trained: Trained,
): { reset: ResetToImported | null; question: ReactNode } {
  const [asked, setAsked] = useState(false);
  const row = query.data;
  const imported = useMemo(
    () => (row ? importedVersionOf(row, draft, trained) : null),
    [row, draft, trained],
  );
  if (imported === null) return { reset: null, question: null };
  const { document, blocked } = imported;
  const onConfirm = () => {
    history.edit(document, t('reset to the imported version'));
    setDayId((day) => (document.days.some(({ id }) => id === day) ? day : document.days[0]!.id));
    setAsked(false);
  };
  return {
    reset: { ask: blocked === null ? () => setAsked(true) : undefined, blocked },
    question: (
      <ConfirmDialog
        open={asked}
        title={t('Reset the program?')}
        body={t(
          'The plan goes back to how it was imported. Your log stays. Nothing is stored until you save.',
        )}
        confirmLabel={t('Reset')}
        onConfirm={onConfirm}
        onCancel={() => setAsked(false)}
      />
    ),
  };
}
