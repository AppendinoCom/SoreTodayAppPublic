import { createContext, useContext, useMemo, useState } from 'react';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import type { Clip } from '../acrossMenu';
import type { ProgramDocument, RoutineDocument, SlotDocument } from '../model';
import { planUnitOf } from '../planUnit';
import { applyDayEdit, resolveProgramDay, weekCountOf } from '../programResolve';
import { defaultReach, fittingReach, weeksInReach, type Reach } from '../reach';
import { routineSlots } from '../routine';
import { changeSlot, type SlotChange } from '../slotPatches';
import { NOTHING_TRAINED, type Trained } from '../trained';
import { useLateEdits, type LateTarget } from '../useLateEdits';
import { t } from '../../text/text';

export type DeskEdit = (next: ProgramDocument, label: string, key?: string) => void;
export type DayChange = (day: RoutineDocument) => RoutineDocument;

/** What is being dragged over the desk. */
export type Drag =
  /** An exercise, or the whole superset it is in. */
  | { kind: 'slot' | 'superset'; slotId: string }
  | { kind: 'day'; dayId: string }
  | { kind: 'week'; week: number };

interface LateSlot extends LateTarget {
  day: string;
  weeks: ReturnType<typeof weeksInReach>;
  label: string;
}

export interface DeskSource {
  kind: 'program' | 'routine';
  program: ProgramDocument;
  edit: DeskEdit;
  /** The program is being trained: weeks behind stay as they were unless asked otherwise. */
  running: boolean;
  /** The days and weeks the log holds in place. */
  trained?: Trained;
  week: number;
  dayId: string;
  /** The exercise picked to begin with, where the page was asked for one. */
  slotId?: string | null;
  onOpen: (week: number, dayId: string) => void;
}

/** Everything the parts of the desk share: what is open, what is picked and how to change it. */
export function useDeskState(source: DeskSource) {
  const { program, edit } = source;
  const catalog = useExerciseCatalog();
  const [slotId, setSlotId] = useState<string | null>(source.slotId ?? null);
  const [across, setAcross] = useState(false);
  const [asked, setReach] = useState<Reach | null>(null);
  const [drag, setDrag] = useState<Drag | null>(null);
  // Where the detail lies over the day, it is there only when asked for.
  const [detailOpen, setDetailOpen] = useState(false);
  const [clip, setClip] = useState<Clip | null>(null);
  const weekCount = weekCountOf(program);
  const week = Math.min(Math.max(source.week, 1), Math.max(1, weekCount));
  const dayId = (program.days.find((day) => day.id === source.dayId) ?? program.days[0])?.id ?? '';
  const day = useMemo(() => resolveProgramDay(program, week, dayId), [program, week, dayId]);
  const slot = routineSlots(day).find((entry) => entry.id === slotId) ?? null;
  const reach = fittingReach(
    asked ?? defaultReach(week, weekCount, source.running),
    week,
    weekCount,
  );
  const reachWeeks = weeksInReach(reach, week, weekCount);
  const editDay = (change: DayChange, label: string, key?: string) =>
    edit(applyDayEdit(program, dayId, reachWeeks, change), label, key);
  const editLater = useLateEdits(({ slotId: id, day: of, weeks, label }: LateSlot, change) =>
    edit(applyDayEdit(program, of, weeks, changeSlot(id, change)), label),
  );
  const exerciseOf = (entry: SlotDocument | null) => catalog.byId.get(entry?.exercise ?? '');
  return {
    ...{ kind: source.kind, program, edit, catalog, weekCount, week, dayId, day },
    /** What the weeks of the program are called. */
    unit: useMemo(() => planUnitOf(program), [program]),
    trained: source.trained ?? NOTHING_TRAINED,
    ...{ slot, slotId, across, setAcross, reach, reachWeeks, setReach, drag, setDrag, editDay },
    detailOpen,
    setDetailOpen,
    clip,
    setClip,
    exerciseOf,
    nameOf: (entry: SlotDocument | null): string => catalog.nameOf(entry?.exercise ?? ''),
    select: (id: string | null) => {
      setSlotId(id);
      if (id !== slotId) setAcross(false);
    },
    open: (nextWeek: number, nextDay: string = dayId) => {
      source.onOpen(nextWeek, nextDay);
      if (nextDay !== dayId) setSlotId(null);
      setAcross(false);
    },
    editSlot: (id: string, change: SlotChange, label: string, key?: string) =>
      editDay(changeSlot(id, change), label, key),
    /** A change the API works out first; it goes to the day and the weeks picked now. */
    editSlotLater: (entry: SlotDocument, change: Promise<SlotChange>) => {
      const label = t('change the session of {name}', {
        name: exerciseOf(entry)?.name ?? t('the exercise'),
      });
      editLater({ slotId: entry.id, day: dayId, weeks: reachWeeks, label }, change);
    },
  };
}

export type Desk = ReturnType<typeof useDeskState>;

const DeskContext = createContext<Desk | null>(null);
export const DeskProvider = DeskContext.Provider;

export function useDesk(): Desk {
  const desk = useContext(DeskContext);
  if (desk === null) throw new Error('The desk is used outside its provider');
  return desk;
}
