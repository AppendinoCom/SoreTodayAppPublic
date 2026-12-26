import { ArrowLeft } from 'lucide-react';
import { Link, Navigate } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { PageHeader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { ImportActions, ImportFlow } from './ImportFlow';
import { useHistoryImport } from './useHistoryImport';
import { t } from '../../text/text';

const back = (
  <Link to="/profile/data" className="link inline-flex items-center gap-1 text-sm">
    <ArrowLeft size={14} /> {t('Settings')}
  </Link>
);

function Import() {
  const history = useHistoryImport();
  const desktop = useDesktop();
  const { stage, startOver } = history;
  const checked = stage.at === 'preview' || stage.at === 'oldApp' ? stage : null;
  // In the header on the desktop, at the foot of the page on a phone.
  const actions = checked && <ImportActions {...history} open={checked} />;
  return (
    <div className="mx-auto max-w-3xl lg:mx-0 lg:max-w-[820px]">
      <PageHeader
        title={
          checked ? t('Import from {app}', { app: checked.app.name }) : t('Import from another app')
        }
        back={back}
        subtitle={
          stage.at === 'choose' || stage.at === 'reading'
            ? t(
                'Pick the app your workouts are in. Nothing is saved until you have checked what comes in.',
              )
            : undefined
        }
        actions={desktop ? actions : undefined}
      />
      <ImportFlow
        history={history}
        done={
          <>
            <Link to="/progress?view=history" className="btn btn-primary">
              {t('Open history')}
            </Link>
            <button type="button" className="btn btn-ghost" onClick={startOver}>
              {t('Import another file')}
            </button>
          </>
        }
      />
      {!desktop && actions && (
        <div className="glass sticky bottom-[76px] z-10 mt-6 flex gap-2 rounded-[18px] px-3 py-2.5">
          {actions}
        </div>
      )}
    </div>
  );
}

/** Taking the history of another app in. It is the lifter's own to do, not their coach's. */
export function ImportPage() {
  const { activeClient } = useAuth();
  return activeClient ? <Navigate to="/profile" replace /> : <Import />;
}
