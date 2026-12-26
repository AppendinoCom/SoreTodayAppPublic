import { useQueryClient } from '@tanstack/react-query';
import { useState } from 'react';
import { Navigate, useNavigate, useParams, useSearchParams } from 'react-router-dom';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { useEditorKeys } from '../../editor/useEditorKeys';
import { useDraftKey, useKeptDraft } from '../../editor/useKeptDraft';
import { PercentLoadsFor } from '../../editor/PercentLoads';
import { routinePlanPath } from '../../programs/paths';
import { EffortFor } from '../../prefs/EffortShown';
import { useUnsavedWarning } from '../../lib/useUnsavedWarning';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useNotice } from '../../ui/Notice';
import { ErrorState, PageLoader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { RoutineDesk } from './RoutineDesk';
import { RoutinePhoneEditor } from './RoutinePhoneEditor';
import {
  useRoutineSave,
  useRoutineSource,
  type RoutineDraft,
  type RoutineSource,
} from './useRoutineEditor';
import { t } from '../../text/text';

/** The loaded routine: the desk on a computer, one column on a phone. */
function OpenRoutineEditor({
  id,
  isNew,
  source,
  draft,
}: {
  id: string;
  isNew: boolean;
  source: RoutineSource;
  draft: RoutineDraft;
}) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const desktop = useDesktop();
  const { history } = source;
  const save = useRoutineSave({ id, isNew, source, notice, queryClient, navigate });
  const [leaveOpen, setLeaveOpen] = useState(false);
  const draftKey = useDraftKey('routine', id, isNew || history.saved?.routine.id === id);
  const kept = useKeptDraft(draftKey, source.query.data?.updated_at ?? null, history);
  const saving = save.mutation.isPending;
  const onSave = () => {
    if (history.dirty && !saving) save.submit(draft);
  };
  useUnsavedWarning(history.dirty);
  useEditorKeys({ save: onSave, undo: history.undo, redo: history.redo });
  const onBack = () => (history.dirty ? setLeaveOpen(true) : navigate('/workouts/routines'));
  const folders = source.foldersQuery.data?.folders ?? [];
  const slotId = useSearchParams()[0].get('slot');
  const page = { draft, history, kept, folders, slotId, saving, onBack, onSave };
  return (
    <EffortFor own={draft.routine.effort}>
      <PercentLoadsFor loads={source.query.data?.percent_loads}>
        {desktop ? (
          <RoutineDesk {...page} saved={!isNew} />
        ) : (
          <RoutinePhoneEditor {...page} isNew={isNew} />
        )}
        <ConfirmDialog
          open={leaveOpen}
          title={t('Leave without saving?')}
          body={t(
            'The changes stay in this browser. The editor offers them when you open the routine again.',
          )}
          confirmLabel={t('Leave')}
          onCancel={() => setLeaveOpen(false)}
          onConfirm={() => navigate('/workouts/routines')}
        />
      </PercentLoadsFor>
    </EffortFor>
  );
}

export function RoutineEditorPage() {
  const { id = 'new' } = useParams();
  const isNew = id === 'new';
  const managed = useManagedByCoach();
  const source = useRoutineSource(id, isNew);
  const { draft } = source.history;
  if (managed.loading) return <PageLoader />;
  if (managed.managed)
    return <Navigate to={isNew ? '/workouts/routines' : routinePlanPath(id)} replace />;
  if (!isNew && source.query.isPending) return <PageLoader label={t('Loading routine…')} />;
  if (!isNew && source.query.isError) {
    return <ErrorState error={source.query.error} onRetry={() => void source.query.refetch()} />;
  }
  if (!draft) return <PageLoader />;
  return <OpenRoutineEditor id={id} isNew={isNew} source={source} draft={draft} />;
}
