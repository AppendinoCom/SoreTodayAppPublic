import type { CatalogExercise, RoutineFolder } from '../../api/types';
import type { DraftHistory } from '../../editor/useDraftHistory';
import { newId, type RoutineDocument, type SlotDocument } from '../../editor/model';
import {
  addSlot,
  renameRoutine,
  setRoutineEffort,
  setRoutineNote,
  setRoutineProgression,
  updateSlot,
} from '../../editor/routine';
import { newSlot, withExercise } from '../../editor/sets';
import { changeSlot } from '../../editor/slotPatches';
import { addToSuperset } from '../../editor/supersets';
import { RoutineDetailsCard, RoutineExercisesCard } from './RoutineEditorCards';
import { RoutineEditorOverlays, type RoutinePickerMode } from './RoutineEditorOverlays';
import type { RoutineDraft } from './useRoutineEditor';
import { t } from '../../text/text';

function applyPick(
  draft: RoutineDocument,
  picker: NonNullable<RoutinePickerMode>,
  exercise: CatalogExercise,
): RoutineDocument {
  const mode = exercise.input_mode ?? 'numeric';
  if (picker.kind === 'replace')
    return updateSlot(draft, withExercise(picker.slot, exercise.id, mode));
  const slot = newSlot(newId(), exercise.id, mode);
  return picker.kind === 'add' ? addSlot(draft, slot) : addToSuperset(picker.slot.id, slot)(draft);
}

interface RoutineEditorPanelsProps {
  draft: RoutineDraft;
  folders: RoutineFolder[];
  exerciseName: (id: string) => string;
  history: DraftHistory<RoutineDraft>;
  picker: RoutinePickerMode;
  editingId: string | null;
  onPicker: (picker: RoutinePickerMode) => void;
  onEditing: (id: string | null) => void;
}

type DraftProps = Pick<RoutineEditorPanelsProps, 'draft' | 'history'>;

/** Changes the routine of the draft, as one step of its history. */
const editOf =
  ({ draft, history }: DraftProps) =>
  (next: RoutineDocument, label: string, key?: string) =>
    history.edit({ ...draft, routine: next }, label, key);

/** The name of the routine, its folder and what goes for all of it. */
function Details({ draft, folders, history }: DraftProps & { folders: RoutineFolder[] }) {
  const { routine } = draft;
  const edit = editOf({ draft, history });
  return (
    <RoutineDetailsCard
      draft={routine}
      folderId={draft.folderId}
      folders={folders}
      onName={(name) => edit(renameRoutine(routine, name), t('rename the routine'), 'name')}
      onNote={(note) => edit(setRoutineNote(routine, note), t('change the note'), 'note')}
      onProgression={(rule) =>
        edit(setRoutineProgression(routine, rule), t('change the progression'))
      }
      onEffort={(effort) => edit(setRoutineEffort(routine, effort), t('change effort tracking'))}
      onFolder={(folderId) => history.edit({ ...draft, folderId }, t('change the folder'))}
    />
  );
}

/** The routine editor of the phone: its details, its exercises and their drawer. */
export function RoutineEditorPanels(props: RoutineEditorPanelsProps) {
  const { draft, folders, exerciseName, history, picker, editingId, onPicker, onEditing } = props;
  const { routine } = draft;
  const edit = editOf(props);
  const editingSlot = (routine.slots ?? []).find((slot) => slot.id === editingId) ?? null;
  const editingName = editingSlot?.exercise ? exerciseName(editingSlot.exercise) : '';
  const onPick = (exercise: CatalogExercise) => {
    if (!picker) return;
    const { name } = exercise;
    const label =
      picker.kind === 'replace' ? t('replace with {name}', { name }) : t('add {name}', { name });
    edit(applyPick(routine, picker, exercise), label);
    onPicker(null);
  };
  return (
    <>
      <div className="space-y-4">
        <Details {...{ draft, folders, history }} />
        <RoutineExercisesCard
          draft={routine}
          exerciseName={exerciseName}
          onAdd={() => onPicker({ kind: 'add' })}
          onChange={(change, label, key) => edit(change(routine), label, key)}
          onEditSlot={(slot: SlotDocument) => onEditing(slot.id)}
          onReplaceSlot={(slot) => onPicker({ kind: 'replace', slot })}
          onAddToSuperset={(slot) => onPicker({ kind: 'join', slot })}
        />
      </div>
      <RoutineEditorOverlays
        editingSlot={editingSlot}
        exerciseName={editingName}
        rule={routine.progression}
        onCloseEditor={() => onEditing(null)}
        onSlotChange={(next) =>
          edit(
            updateSlot(routine, next),
            t('change {name}', { name: editingName }),
            `slot-${next.id}`,
          )
        }
        onLateSlotChange={(id, change) =>
          edit(
            changeSlot(id, change)(routine),
            editingName
              ? t('change the session of {name}', { name: editingName })
              : t('change the session of an exercise'),
          )
        }
        picker={picker}
        onPick={onPick}
        onClosePicker={() => onPicker(null)}
      />
    </>
  );
}
