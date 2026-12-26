import type { ReactNode } from 'react';
import { ImportActions, ImportFlow } from './ImportFlow';
import { useHistoryImport } from './useHistoryImport';
import { t } from '../../text/text';

/**
 * The import inside the first start: `children` stand under the apps while none was picked, such
 * as the way on for someone with nothing to bring.
 */
export function SetupImport({ onDone, children }: { onDone: () => void; children: ReactNode }) {
  const history = useHistoryImport();
  const { stage } = history;
  return (
    <>
      <ImportFlow
        history={history}
        done={
          <button type="button" className="btn btn-primary" onClick={onDone}>
            {t('Continue')}
          </button>
        }
      />
      {(stage.at === 'preview' || stage.at === 'oldApp') && (
        <div className="mt-6 flex flex-wrap justify-end gap-2">
          <ImportActions {...history} open={stage} />
        </div>
      )}
      {(stage.at === 'choose' || stage.at === 'reading') && children}
    </>
  );
}
