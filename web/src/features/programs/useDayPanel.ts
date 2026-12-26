import { useEffect, useState } from 'react';
import type { CatalogExercise } from '../../api/types';
import type { AcrossDay, Clip } from '../../editor/acrossMenu';
import {
  newId,
  type ProgramDocument,
  type RoutineDocument,
  type SlotDocument,
} from '../../editor/model';
import {
  applyDayEdit,
  resolveProgramDay,
  setDayProgression,
  weekCountOf,
  type WeekScope,
} from '../../editor/programResolve';
import { planUnitOf } from '../../editor/planUnit';
import { weeksInReach } from '../../editor/reach';
import { addSlot } from '../../editor/routine';
import { newSlot, withExercise } from '../../editor/sets';
import { moveSlotsToDay, moveSlotToDay } from '../../editor/slotMoves';
import { changedFields, changeSlot } from '../../editor/slotPatches';
import { addToSuperset } from '../../editor/supersets';
import { withNewTechnique } from '../../editor/techniques';
import type { DraftHistory } from '../../editor/useDraftHistory';
import { t } from '../../text/text';

type PickerMode = { kind: 'add' } | { kind: 'replace' | 'join'; slot: SlotDocument } | null;

export interface DayPanelDeps {
  program: ProgramDocument;
  dayId: string;
  scope: WeekScope;
  /** The weeks a change goes to: those of the scope, or the later ones too. */
  weeks: WeekScope | number[];
  onWeek: (week: number) => void;
  onEdit: DraftHistory<ProgramDocument>['edit'];
  /** The exercise the page was asked to open, until it is. */
  slotId: string | null;
  onSlotOpened: () => void;
}

function viewWeek(program: ProgramDocument, scope: WeekScope): number {
  const count = weekCountOf(program);
  if (count === 0) return 1;
  if (scope === 'all') return 1;
  return Math.min(Math.max(scope, 1), count);
}

/** The same weeks one by one; a program without weeks has one. */
const weekList = (weeks: WeekScope | number[], program: ProgramDocument): number[] => {
  if (Array.isArray(weeks)) return weeks;
  return weeks === 'all' ? weeksInReach('all', 1, weekCountOf(program)) : [weeks];
};

/** What an exercise can do beyond its day: through the weeks, to another day, a new technique. */
function useProgramPart({
  program,
  dayId,
  weeks,
  onEdit,
}: Pick<DayPanelDeps, 'program' | 'dayId' | 'weeks' | 'onEdit'>) {
  const [acrossId, setAcrossId] = useState<string | null>(null);
  // What the exercise does in one week, copied to be pasted into another.
  const [clip, setClip] = useState<Clip | null>(null);
  const across: AcrossDay = {
    ...{ program, dayId, unit: planUnitOf(program), edit: onEdit, clip, setClip },
  };
  return {
    ...{ across, acrossId, setAcrossId },
    moveToDay: (slot: SlotDocument, name: string, to: { id: string; name: string }) => {
      const move = { from: dayId, slotId: slot.id, to: to.id, weeks: weekList(weeks, program) };
      onEdit(
        moveSlotToDay(program, move).program,
        t('move {exercise} to {day}', { exercise: name, day: to.name }),
      );
    },
    supersetToDay: (members: readonly SlotDocument[], to: { id: string; name: string }) => {
      const slotIds = members.map((slot) => slot.id);
      const move = { from: dayId, slotIds, to: to.id, weeks: weekList(weeks, program) };
      onEdit(
        moveSlotsToDay(program, move).program,
        t('move the superset to {day}', { day: to.name }),
      );
    },
    addTechnique: (slotId: string, name: string) => {
      const added = withNewTechnique(program, name);
      onEdit(
        applyDayEdit(added.program, dayId, weeks, changeSlot(slotId, added.use)),
        t('add the technique {name}', { name: name.trim() }),
      );
    },
  };
}

/** The exercise in the drawer: the one picked, or the one the page was asked to open. */
function useEditing(slotId: string | null, onSlotOpened: () => void) {
  const editing = useState<string | null>(null);
  const [, setEditingId] = editing;
  useEffect(() => {
    if (slotId === null) return;
    setEditingId(slotId);
    onSlotOpened();
  }, [slotId]);
  return editing;
}

/** The day on screen and what the lifter can do to it, in the picked week or in every week. */
export function useDayPanel(deps: DayPanelDeps) {
  const { program, dayId, scope, weeks, onWeek, onEdit, slotId, onSlotOpened } = deps;
  const [editingId, setEditingId] = useEditing(slotId, onSlotOpened);
  const [picker, setPicker] = useState<PickerMode>(null);
  const week = viewWeek(program, scope);
  const resolved = resolveProgramDay(program, week, dayId);
  const editingSlot = (resolved.slots ?? []).find((slot) => slot.id === editingId) ?? null;
  const baseDay = program.days.find((day) => day.id === dayId) ?? resolved;
  const transform = (
    change: (day: RoutineDocument) => RoutineDocument,
    label: string,
    key?: string,
  ) => onEdit(applyDayEdit(program, dayId, weeks, change), label, key);
  const pickExercise = (exercise: CatalogExercise) => {
    if (!picker) return;
    const mode = exercise.input_mode ?? 'numeric';
    if (picker.kind === 'replace') {
      transform(
        changeSlot(picker.slot.id, (slot) => withExercise(slot, exercise.id, mode)),
        t('replace with {name}', { name: exercise.name }),
      );
    } else {
      const slot = newSlot(newId(), exercise.id, mode);
      const add =
        picker.kind === 'add'
          ? (day: RoutineDocument) => addSlot(day, slot)
          : addToSuperset(picker.slot.id, slot);
      transform(add, t('add {name}', { name: exercise.name }));
    }
    setPicker(null);
  };
  return {
    ...useProgramPart({ program, dayId, weeks, onEdit }),
    ...{ resolved, baseDay, week },
    editWeekOf: (slotId: string, inWeek: number) => {
      onWeek(inWeek);
      setEditingId(slotId);
    },
    editingSlot,
    picker,
    setPicker,
    openSlot: (slot: SlotDocument) => setEditingId(slot.id),
    closeSlot: () => setEditingId(null),
    changeSlot: (before: SlotDocument, after: SlotDocument, name: string) =>
      transform(
        changeSlot(before.id, changedFields(before, after)),
        t('change {name}', { name }),
        `slot-${before.id}`,
      ),
    editName: (name: string) =>
      transform((day) => ({ ...day, name }), t('rename the day'), `day-name-${dayId}`),
    editProgression: (rule: string) =>
      onEdit(setDayProgression(program, dayId, rule), t('change the progression')),
    transform,
    pickSlot: (slot: SlotDocument) => setPicker({ kind: 'replace', slot }),
    pickForSuperset: (slot: SlotDocument) => setPicker({ kind: 'join', slot }),
    pickExercise,
  };
}
