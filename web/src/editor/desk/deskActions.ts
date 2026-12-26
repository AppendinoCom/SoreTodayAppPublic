import type { CatalogExercise } from '../../api/types';
import { newId, type ProgramDocument, type SlotDocument } from '../model';
import {
  addDay,
  addWeek,
  duplicateDay,
  duplicateWeek,
  flattenWeeks,
  moveDay,
  moveWeek,
  removeDay,
  removeWeek,
} from '../program';
import { changeDayBase, setDayProgression, weekCountOf } from '../programResolve';
import { addSlot, removeSlot, setRoutineNote } from '../routine';
import { newSlot, withExercise } from '../sets';
import { duplicateSlot, moveSlotsToDay, moveSlotToDay, placeSlot } from '../slotMoves';
import {
  addToSuperset,
  joinWithNext,
  moveByOne,
  placeSuperset,
  supersetOf,
  takeOutOfSuperset,
} from '../supersets';
import type { Desk } from './useDesk';
import { t } from '../../text/text';

const inputModeOf = (exercise: CatalogExercise): string => exercise.input_mode ?? 'numeric';
const nameOfDay = (program: ProgramDocument, id: string): string =>
  program.days.find((day) => day.id === id)?.name ?? t('the day');

/** What can be done with one exercise of the open day, in the weeks a change reaches. */
export function slotActions(desk: Desk, slot: SlotDocument) {
  const name = desk.nameOf(slot);
  return {
    replace: (exercise: CatalogExercise) =>
      desk.editSlot(
        slot.id,
        (entry) => withExercise(entry, exercise.id, inputModeOf(exercise)),
        t('replace {name} with {other}', { name, other: exercise.name }),
      ),
    duplicate: () => {
      const id = newId();
      desk.editDay(duplicateSlot(slot.id, id), t('duplicate {name}', { name }));
      desk.select(id);
    },
    remove: () => {
      desk.editDay((day) => removeSlot(day, slot.id), t('remove {name}', { name }));
      desk.select(null);
    },
    move: (by: 1 | -1) => desk.editDay(moveByOne(slot.id, by), t('move {name}', { name })),
    join: (nextId: string) =>
      desk.editDay(joinWithNext(slot.id, nextId), t('superset {name}', { name })),
    leave: () =>
      desk.editDay(takeOutOfSuperset(slot.id), t('take {name} out of the superset', { name })),
  };
}

/** Drops an exercise before `followers` of the open day. */
export function dropSlot(desk: Desk, slotId: string, followers: readonly string[]): void {
  const slot = desk.day.slots?.find((entry) => entry.id === slotId) ?? null;
  desk.editDay(placeSlot(slotId, followers), t('move {name}', { name: desk.nameOf(slot) }));
}

/** Drops the whole superset of `slotId` before `followers`. */
export const dropSuperset = (desk: Desk, slotId: string, followers: readonly string[]): void =>
  desk.editDay(placeSuperset(slotId, followers), t('move the superset'));

export function sendSlotToDay(desk: Desk, slotId: string, to: string): void {
  const slot = desk.day.slots?.find((entry) => entry.id === slotId) ?? null;
  const moved = moveSlotToDay(desk.program, {
    from: desk.dayId,
    slotId,
    to,
    weeks: desk.reachWeeks,
  });
  desk.edit(
    moved.program,
    t('move {name} to {day}', {
      name: desk.nameOf(slot),
      day: nameOfDay(desk.program, to),
    }),
  );
  desk.select(null);
}

/** Sends the whole superset of `slotId` to another day, in the weeks a change reaches. */
export function sendSupersetToDay(desk: Desk, slotId: string, to: string): void {
  const { program, dayId, day, reachWeeks, edit } = desk;
  const slotIds = supersetOf(day, slotId).map((slot) => slot.id);
  const moved = moveSlotsToDay(program, { from: dayId, slotIds, to, weeks: reachWeeks });
  edit(moved.program, t('move the superset to {day}', { day: nameOfDay(program, to) }));
  desk.select(null);
}

export function addExercise(desk: Desk, exercise: CatalogExercise): void {
  const slot = newSlot(newId(), exercise.id, inputModeOf(exercise));
  desk.editDay((day) => addSlot(day, slot), t('add {name}', { name: exercise.name }));
  desk.select(slot.id);
}

/** Adds an exercise last in the superset of `member`. */
export function addToSupersetOf(desk: Desk, member: SlotDocument, exercise: CatalogExercise): void {
  const slot = newSlot(newId(), exercise.id, inputModeOf(exercise));
  desk.editDay(
    addToSuperset(member.id, slot),
    t('add {name} to the superset', { name: exercise.name }),
  );
  desk.select(slot.id);
}

function dayListActions({ program, edit, week, dayId, open }: Desk) {
  return {
    addDay: () => {
      const next = addDay(program);
      edit(next, t('add a day'));
      open(week, next.days.at(-1)?.id);
    },
    duplicateDay: (id: string) => {
      const next = duplicateDay(program, id);
      edit(next, t('duplicate {day}', { day: nameOfDay(program, id) }));
      open(week, next.days[next.days.findIndex((day) => day.id === id) + 1]?.id);
    },
    removeDay: (id: string) => {
      const next = removeDay(program, id);
      edit(next, t('delete {day}', { day: nameOfDay(program, id) }));
      if (id === dayId) open(week, next.days[0]?.id ?? '');
    },
    moveDay: (id: string, to: number) => {
      const from = program.days.findIndex((day) => day.id === id);
      edit(moveDay(program, from, to), t('move {day}', { day: nameOfDay(program, id) }));
    },
  };
}

function weekActions({ program, edit, week, unit, open }: Desk) {
  const weekOf = (from: number, to: number) => {
    // The open week stays open wherever it went.
    const order = Array.from({ length: weekCountOf(program) }, (_, index) => index + 1);
    order.splice(to - 1, 0, ...order.splice(from - 1, 1));
    return order.indexOf(week) + 1;
  };
  return {
    addWeeks: (count: number) => {
      edit(
        addWeek(program, count),
        count === 1
          ? t('add a {unit, select, Cycle{cycle} other{week}}', { unit })
          : t(
              'add {count, plural, one{{count} {unit, select, Cycle{cycle} other{week}}} other{{count} {unit, select, Cycle{cycles} other{weeks}}}}',
              { count, unit },
            ),
      );
      open(weekCountOf(program) + 1);
    },
    duplicateWeek: (number: number) => {
      edit(
        duplicateWeek(program, number),
        t('duplicate {unit, select, Cycle{cycle} other{week}} {week}', { unit, week: number }),
      );
      open(number + 1);
    },
    removeWeek: (number: number) => {
      edit(
        removeWeek(program, number),
        t('delete {unit, select, Cycle{cycle} other{week}} {week}', { unit, week: number }),
      );
      open(number < week || number === weekCountOf(program) ? Math.max(1, week - 1) : week);
    },
    moveWeek: (from: number, to: number) => {
      edit(
        moveWeek(program, from, to),
        t('move {unit, select, Cycle{cycle} other{week}} {week}', { unit, week: from }),
      );
      open(weekOf(from, to));
    },
    flatten: () => {
      edit(
        flattenWeeks(program),
        t('take the {unit, select, Cycle{cycles} other{weeks}} off', { unit }),
      );
      open(1);
    },
  };
}

/** The structure of the program: its days and weeks. */
export const planActions = (desk: Desk) => ({
  ...dayListActions(desk),
  ...weekActions(desk),
});

type DayDesk = Pick<Desk, 'program' | 'dayId' | 'day' | 'edit'>;

/** Changes of the open day itself; they hold in every week, whatever the reach is. */
export function dayActions({ program, dayId, day, edit }: DayDesk) {
  return {
    setNote: (note: string) =>
      edit(
        changeDayBase(program, dayId, (entry) => setRoutineNote(entry, note)),
        t('change the note of {name}', { name: day.name }),
        `day-note-${dayId}`,
      ),
    setProgression: (rule: string) =>
      edit(
        setDayProgression(program, dayId, rule),
        t('change the progression of {name}', { name: day.name }),
      ),
  };
}
