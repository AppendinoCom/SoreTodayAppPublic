import { RotateCcw } from 'lucide-react';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { KeptDraftLine } from '../../editor/KeptDraftLine';
import type { ProgramDocument } from '../../editor/model';
import type { WeekScope } from '../../editor/programResolve';
import { canRemoveDay, type Trained } from '../../editor/trained';
import { PlanOrCheck, useCheckView } from '../../planCheck/DraftCheck';
import { DraftBrief } from '../../planCheck/PlanCheckBrief';
import type { Place } from '../../planCheck/places';
import type { DraftHistory } from '../../editor/useDraftHistory';
import type { KeptDraft } from '../../editor/useKeptDraft';
import { ProgramEditorHeader } from './ProgramEditorCards';
import { ProgramEditorPanels } from './ProgramEditorPanels';
import type { ResetToImported } from './useResetToImported';
import type { ProgramSource, useProgramDialogState, useProgramStructure } from './useProgramEditor';
import { t } from '../../text/text';

interface ProgramPhoneEditorProps {
  isNew: boolean;
  draft: ProgramDocument;
  history: DraftHistory<ProgramDocument>;
  kept: KeptDraft<ProgramDocument>;
  saving: boolean;
  trained: Trained;
  reset: ResetToImported | null;
  source: ProgramSource;
  scope: WeekScope;
  dayId: string;
  days: Array<{ id: string; name: string }>;
  structure: ReturnType<typeof useProgramStructure>;
  dialogs: ReturnType<typeof useProgramDialogState>;
  onBack: () => void;
  onExport: () => void;
  onSave: () => void;
}

/** The plan itself: its weeks, its days and the open day. */
function Panels(props: ProgramPhoneEditorProps & { onCheck: () => void }) {
  const { draft, history, source, scope, dayId, structure, dialogs, reset } = props;
  const catalog = useExerciseCatalog();
  return (
    <>
      <ProgramEditorPanels
        draft={draft}
        scope={scope}
        days={props.days}
        selectedDayId={dayId}
        slotId={source.slotId}
        onSlotOpened={() => source.setSlotId(null)}
        exerciseName={catalog.nameOf}
        history={history}
        setScope={source.setScope}
        setDayId={source.setDayId}
        onAddWeeks={structure.addWeeksAction}
        onOpenSettings={() => dialogs.setWeekDialog(scope === 'all' ? 1 : scope)}
        onAddDay={structure.addDayAction}
        onDuplicateDay={() => structure.duplicateDayAction(dayId)}
        onRemoveDay={canRemoveDay(props.trained, dayId) && (() => dialogs.setDeleteDayId(dayId))}
      />
      <div className="mt-4">
        <DraftBrief draft={{ program: draft }} isDesk={false} onOpen={props.onCheck} />
      </div>
      {reset && (
        <div className="mt-6">
          <button
            type="button"
            className="btn btn-ghost btn-sm"
            disabled={!reset.ask}
            onClick={reset.ask}
          >
            <RotateCcw size={14} /> {t('Reset to the imported version')}
          </button>
          {reset.blocked && <p className="mt-1 text-xs text-mu">{reset.blocked}</p>}
        </div>
      )}
    </>
  );
}

/** The program editor on a phone: one column, an exercise in a drawer. */
export function ProgramPhoneEditor(props: ProgramPhoneEditorProps) {
  const { draft, history, source } = props;
  const view = useCheckView();
  const openPlace = ({ week, dayId, slotId }: Place) => {
    if (week !== null) source.setScope(week);
    if (dayId !== null) source.setDayId(dayId);
    source.setSlotId(slotId);
  };
  return (
    <>
      <ProgramEditorHeader
        isNew={props.isNew}
        title={draft.name}
        dirty={history.dirty}
        steps={history}
        saving={props.saving}
        onBack={props.onBack}
        onExport={props.onExport}
        onSave={props.onSave}
      />
      <PlanOrCheck view={view} isDesk={false} draft={{ program: draft }} onPlace={openPlace}>
        <KeptDraftLine kept={props.kept} />
        <Panels {...props} onCheck={() => view.show(true)} />
      </PlanOrCheck>
    </>
  );
}
