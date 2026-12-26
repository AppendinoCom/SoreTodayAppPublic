import type { CatalogExercise } from '../../api/types';
import { ExercisePicker } from '../../editor/ExercisePicker';
import type { SlotDocument } from '../../editor/model';
import { SlotEditor } from '../../editor/SlotEditor';
import type { SlotChange } from '../../editor/slotPatches';
import { t } from '../../text/text';

/** What the library was opened for; an exercise joins the superset of the given one. */
export type RoutinePickerMode =
  { kind: 'add' } | { kind: 'replace' | 'join'; slot: SlotDocument } | null;

const PICK_TITLE = {
  add: t('Add an exercise'),
  replace: t('Replace exercise'),
  join: t('Add exercise to superset'),
};

export function RoutineEditorOverlays({
  editingSlot,
  exerciseName,
  rule,
  onCloseEditor,
  onSlotChange,
  onLateSlotChange,
  picker,
  onPick,
  onClosePicker,
}: {
  editingSlot: SlotDocument | null;
  exerciseName: string;
  /** The rule of the whole routine. */
  rule: string | undefined;
  onCloseEditor: () => void;
  onSlotChange: (slot: SlotDocument) => void;
  onLateSlotChange: (slotId: string, change: SlotChange) => void;
  picker: RoutinePickerMode;
  onPick: (exercise: CatalogExercise) => void;
  onClosePicker: () => void;
}) {
  return (
    <>
      <SlotEditor
        open={editingSlot !== null}
        slot={editingSlot}
        withAlternatives
        exerciseName={exerciseName}
        whole={{ what: 'routine', rule }}
        onClose={onCloseEditor}
        onChange={onSlotChange}
        onLateChange={onLateSlotChange}
      />
      <ExercisePicker
        open={picker !== null}
        title={PICK_TITLE[picker?.kind ?? 'add']}
        onClose={onClosePicker}
        onPick={onPick}
      />
    </>
  );
}
