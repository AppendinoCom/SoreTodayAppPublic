import { useState } from 'react';
import type { RoutineFolder } from '../../api/types';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { KeptDraftLine } from '../../editor/KeptDraftLine';
import type { DraftHistory } from '../../editor/useDraftHistory';
import type { KeptDraft } from '../../editor/useKeptDraft';
import { PlanOrCheck, useCheckView } from '../../planCheck/DraftCheck';
import { DraftBrief } from '../../planCheck/PlanCheckBrief';
import { RoutineEditorHeader } from './RoutineEditorCards';
import type { RoutinePickerMode } from './RoutineEditorOverlays';
import { RoutineEditorPanels } from './RoutineEditorPanels';
import type { RoutineDraft } from './useRoutineEditor';

/** The routine editor on a phone: one column, an exercise in a drawer. */
export function RoutinePhoneEditor({
  isNew,
  draft,
  history,
  kept,
  folders,
  slotId,
  saving,
  onBack,
  onSave,
}: {
  isNew: boolean;
  draft: RoutineDraft;
  history: DraftHistory<RoutineDraft>;
  kept: KeptDraft<RoutineDraft>;
  folders: RoutineFolder[];
  /** The exercise the page was asked to open. */
  slotId: string | null;
  saving: boolean;
  onBack: () => void;
  onSave: () => void;
}) {
  const catalog = useExerciseCatalog();
  const [picker, setPicker] = useState<RoutinePickerMode>(null);
  const [editingId, setEditingId] = useState<string | null>(slotId);
  const view = useCheckView();
  const checked = { routine: draft.routine };
  return (
    <>
      <RoutineEditorHeader
        isNew={isNew}
        title={draft.routine.name}
        dirty={history.dirty}
        steps={history}
        saving={saving}
        onBack={onBack}
        onSave={onSave}
      />
      <PlanOrCheck
        {...{ view, draft: checked, isDesk: false }}
        onPlace={(place) => setEditingId(place.slotId)}
      >
        <KeptDraftLine kept={kept} />
        <RoutineEditorPanels
          {...{ draft, history, folders, picker, editingId }}
          exerciseName={catalog.nameOf}
          onPicker={setPicker}
          onEditing={setEditingId}
        />
        <div className="mt-4">
          <DraftBrief draft={checked} isDesk={false} onOpen={() => view.show(true)} />
        </div>
      </PlanOrCheck>
    </>
  );
}
