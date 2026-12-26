import { useRef, useState, type ReactNode } from 'react';
import { useNavigate } from 'react-router-dom';
import type { PlanImportResult } from '../api/types';
import { newId } from '../editor/model';
import { ConfirmDialog } from '../ui/ConfirmDialog';
import { useNotice } from '../ui/Notice';
import { contentsOf, importOfFile, type PlanImport } from './planFile';
import { usePlanImport } from './usePlanImport';
import { t } from '../text/text';

/** Where what came in is: the program, or the routines. */
const pathOf = ({ program_ids: [program] }: PlanImportResult): string =>
  program ? `/workouts/programs/${encodeURIComponent(program)}` : '/workouts/routines';

/**
 * Bringing in a plan file of the app or an older program: picks the file, says what is in it and
 * imports it once agreed. `element` belongs somewhere on the page.
 */
export function usePlanFileImport(): { choose: () => void; pending: boolean; element: ReactNode } {
  const input = useRef<HTMLInputElement>(null);
  const navigate = useNavigate();
  const notice = useNotice();
  const [read, setRead] = useState<PlanImport | null>(null);
  const plan = usePlanImport((result) => {
    setRead(null);
    navigate(pathOf(result), { state: { importWarnings: result.warnings } });
  });
  const onFile = async (file: File | undefined) => {
    if (!file) return;
    try {
      setRead(importOfFile(await file.text(), newId(), new Date()));
    } catch (error) {
      notice.error(error);
    } finally {
      if (input.current) input.current.value = '';
    }
  };
  const contents = read && contentsOf(read);
  return {
    choose: () => input.current?.click(),
    pending: plan.isPending,
    element: (
      <>
        <input
          ref={input}
          type="file"
          accept="application/json,.json"
          className="hidden"
          onChange={(event) => void onFile(event.target.files?.[0])}
        />
        <ConfirmDialog
          open={contents !== null}
          title={
            contents?.name ? t('Import “{name}”', { name: contents.name }) : t('Import this plan')
          }
          body={
            <>
              {contents?.counts && <p className="mb-2 text-tx">{contents.counts}</p>}
              <p>
                {t(
                  'A routine or program you already have from this file is updated to it, the rest is added. Nothing else changes, and no workouts come with it.',
                )}
              </p>
            </>
          }
          confirmLabel={t('Import')}
          busy={plan.isPending}
          onConfirm={() => read && plan.mutate(read)}
          onCancel={() => setRead(null)}
        />
      </>
    ),
  };
}
