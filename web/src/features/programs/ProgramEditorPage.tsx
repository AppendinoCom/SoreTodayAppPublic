import { Navigate, useLocation, useNavigate, useParams } from 'react-router-dom';
import { useQueryClient } from '@tanstack/react-query';
import { useMemo } from 'react';
import { usePlanExport } from '../../planFiles/usePlanExport';
import { useUnsavedWarning } from '../../lib/useUnsavedWarning';
import { useNotice } from '../../ui/Notice';
import { ErrorState, PageLoader } from '../../ui/States';
import { weekCountOf, type WeekScope } from '../../editor/programResolve';
import type { ProgramDocument } from '../../editor/model';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { ProgramEditorOverlays } from './ProgramEditorOverlays';
import { ProgramPhoneEditor } from './ProgramPhoneEditor';
import {
  useProgramDialogState,
  useProgramSave,
  useProgramSource,
  useProgramStructure,
  type ProgramSource,
} from './useProgramEditor';
import { ImportNotes } from './ImportNotes';
import { ProgramDesk } from './ProgramDesk';
import { useResetToImported } from './useResetToImported';
import { useDraftKey, useKeptDraft } from '../../editor/useKeptDraft';
import { useEditorKeys } from '../../editor/useEditorKeys';
import { NOTHING_TRAINED } from '../../editor/trained';
import { PercentLoadsFor } from '../../editor/PercentLoads';
import { EffortFor } from '../../prefs/EffortShown';
import { programPlanPath } from '../../programs/paths';
import { rekeyed } from '../../editor/weekKeys';
import { useDesktop } from '../../ui/useDesktop';
import { t } from '../../text/text';

function programView(draft: ProgramDocument, scope: WeekScope, dayId: string) {
  const count = weekCountOf(draft);
  const rawDay = draft.days.some((day) => day.id === dayId) ? dayId : (draft.days[0]?.id ?? '');
  const viewWeek = count === 0 ? 1 : scope === 'all' ? 1 : Math.min(Math.max(scope, 1), count);
  const weekDoc = draft.weeks?.[viewWeek - 1] ?? {};
  const days = draft.days.map((day) => ({
    id: day.id,
    name: weekDoc.dayNames?.[day.id] ?? day.name,
  }));
  return { rawDay, days };
}

/** Exports the program once it is saved: the file holds what is stored. */
function useProgramExport(id: string, canExport: boolean) {
  const exportPlan = usePlanExport();
  const notice = useNotice();
  return () => {
    if (canExport) void exportPlan({ program: id });
    else notice.error(new Error(t('Save the program first; the file holds what is saved')));
  };
}

/** The draft kept in this browser; its weeks go by the saved ones, as the next visit loads them. */
function useKeptProgram(source: ProgramSource, id: string, ready: boolean) {
  const { history, query } = source;
  const { draft, saved } = history;
  const kept = useMemo(() => (draft && saved ? rekeyed(draft, saved) : draft), [draft, saved]);
  const key = useDraftKey('program', id, ready);
  return useKeptDraft(key, query.data?.updated_at ?? null, { ...history, draft: kept });
}

interface OpenProgram {
  id: string;
  isNew: boolean;
  source: ProgramSource;
  draft: ProgramDocument;
}

/** The loaded program: the desk on a computer, one column on a phone. */
function OpenProgramEditor({ id, isNew, source, draft }: OpenProgram) {
  const navigate = useNavigate();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const desktop = useDesktop();
  const { history } = source;
  const save = useProgramSave({ id, isNew, source, notice, queryClient, navigate });
  const structure = useProgramStructure(history, source.setDayId, source.setScope);
  const scope: WeekScope = weekCountOf(draft) > 0 ? source.scope : 'all';
  const view = programView(draft, scope, source.dayId);
  const trained = source.query.data?.trained ?? NOTHING_TRAINED;
  const dialogs = useProgramDialogState(draft, view.days, structure, trained);
  const exportPlan = useProgramExport(id, !isNew && !history.dirty);
  const { reset, question } = useResetToImported(source, draft, trained);
  const kept = useKeptProgram(source, id, isNew || history.saved?.id === id);
  const onSave = () => {
    if (history.dirty && !save.save.isPending) save.submit(draft);
  };
  useUnsavedWarning(history.dirty);
  useEditorKeys({ save: onSave, undo: history.undo, redo: history.redo });
  const page = {
    ...{ draft, history, kept, trained, reset },
    saving: save.save.isPending,
    onBack: () => (history.dirty ? dialogs.setLeaveOpen(true) : navigate('/workouts/programs')),
    onExport: exportPlan,
    onSave,
  };
  return (
    <EffortFor own={draft.effort}>
      <PercentLoadsFor loads={source.query.data?.percent_loads}>
        {desktop ? (
          <ProgramDesk
            {...page}
            running={source.query.data?.run != null}
            week={scope === 'all' ? 1 : scope}
            dayId={view.rawDay}
            slotId={source.slotId}
            onOpen={(week, dayId) => {
              source.setScope(week);
              source.setDayId(dayId);
            }}
          />
        ) : (
          <ProgramPhoneEditor
            {...page}
            {...{ isNew, source, scope, structure, dialogs }}
            dayId={view.rawDay}
            days={view.days}
          />
        )}
        {question}
        <ImportNotes />
        <ProgramEditorOverlays dialogs={dialogs} structure={structure} navigate={navigate} />
      </PercentLoadsFor>
    </EffortFor>
  );
}

export function ProgramEditorPage() {
  const { id = 'new' } = useParams();
  const { search } = useLocation();
  const isNew = id === 'new';
  const managed = useManagedByCoach();
  const source = useProgramSource(id, isNew);
  const { draft } = source.history;
  if (managed.loading) return <PageLoader />;
  if (managed.managed)
    return (
      <Navigate to={isNew ? '/workouts/programs' : `${programPlanPath(id)}${search}`} replace />
    );
  if (!isNew && source.query.isPending) return <PageLoader label={t('Loading program…')} />;
  if (!isNew && source.query.isError) {
    return <ErrorState error={source.query.error} onRetry={() => void source.query.refetch()} />;
  }
  if (!draft) return <PageLoader />;
  return <OpenProgramEditor id={id} isNew={isNew} source={source} draft={draft} />;
}
