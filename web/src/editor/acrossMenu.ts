import type { MenuItem } from '../ui/Menu';
import {
  copyOfSlot,
  emptyWeeks,
  pasteIntoWeeks,
  removeFromWeek,
  replaceFromWeek,
  type WeekOfSlot,
} from './acrossWeeks';
import type { Loose, ProgramDocument, SlotDocument } from './model';
import type { PlanUnit } from './planUnit';
import { moveSlotToDay } from './slotMoves';
import { t } from '../text/text';

/** What an exercise does in one week, copied to be pasted into others. */
export interface Clip {
  fields: Loose;
  from: string;
}

/** The day whose exercise is looked at through the weeks, and how it is changed. */
export interface AcrossDay {
  program: ProgramDocument;
  dayId: string;
  unit: PlanUnit;
  edit: (next: ProgramDocument, label: string) => void;
  clip: Clip | null;
  setClip: (clip: Clip) => void;
}

/** Puts what was copied into the week. */
function pasteItem(at: AcrossDay, slotId: string, name: string, week: number): MenuItem {
  const { program, dayId, unit, edit, clip } = at;
  return {
    label: clip ? t('Paste {copied}', { copied: clip.from }) : t('Paste'),
    disabled: clip === null,
    onSelect: () =>
      clip &&
      edit(
        pasteIntoWeeks(program, dayId, slotId, clip.fields, [week]),
        t('paste {name} into {unit, select, Cycle{cycle} other{week}} {week}', {
          name,
          unit,
          week,
        }),
      ),
  };
}

/** Moves the exercise to each other day, in this week only. */
function moveItems(at: AcrossDay, slotId: string, name: string, week: number): MenuItem[] {
  const { program, dayId, unit, edit } = at;
  const otherDays = program.days.filter((day) => day.id !== dayId);
  return otherDays.map((day, index) => ({
    label: t('Move to {day} this {unit, select, Cycle{cycle} other{week}}', {
      day: day.name,
      unit,
    }),
    ruled: index === 0,
    onSelect: () =>
      edit(
        moveSlotToDay(program, { from: dayId, slotId, to: day.id, weeks: [week] }).program,
        t('move {name} to {day} in {unit, select, Cycle{cycle} other{week}} {week}', {
          name,
          day: day.name,
          unit,
          week,
        }),
      ),
  }));
}

/** What can be done with the exercise in one week. */
export function weekMenu(at: AcrossDay, slotId: string, name: string, row: WeekOfSlot): MenuItem[] {
  const { program, dayId, unit, edit } = at;
  const { week, slot } = row;
  const paste = pasteItem(at, slotId, name, week);
  if (slot === null) return [paste];
  return [
    {
      label: t('Copy'),
      onSelect: () =>
        at.setClip({
          fields: copyOfSlot(slot),
          from: t('{unit, select, Cycle{cycle} other{week}} {week} of {name}', {
            unit,
            week,
            name,
          }),
        }),
    },
    paste,
    {
      label: t('Make every {unit, select, Cycle{cycle} other{week}} like this one', { unit }),
      onSelect: () =>
        edit(
          replaceFromWeek(program, dayId, slotId, week),
          t(
            'make every {unit, select, Cycle{cycle} other{week}} of {name} like {unit, select, Cycle{cycle} other{week}} {week}',
            { unit, name, week },
          ),
        ),
    },
    ...moveItems(at, slotId, name, week),
    {
      label: t('Leave out this {unit, select, Cycle{cycle} other{week}}', { unit }),
      danger: true,
      ruled: true,
      onSelect: () =>
        edit(
          removeFromWeek(program, dayId, slotId, week),
          t('take {name} out of {unit, select, Cycle{cycle} other{week}} {week}', {
            name,
            unit,
            week,
          }),
        ),
    },
  ];
}

/** Fills the weeks without the exercise from one that has it; null where none lacks it. */
export function copyToEmpty(
  { program, dayId, unit, edit }: AcrossDay,
  { slot, week, name }: { slot: SlotDocument; week: number; name: string },
  rows: readonly WeekOfSlot[],
): { label: string; run: () => void } | null {
  const empty = emptyWeeks(rows);
  if (empty.length === 0) return null;
  return {
    label:
      empty.length === 1
        ? t(
            'Copy {unit, select, Cycle{cycle} other{week}} {week} to the empty {unit, select, Cycle{cycle} other{week}}',
            { unit, week },
          )
        : t(
            'Copy {unit, select, Cycle{cycle} other{week}} {week} to {count, plural, one{{count} empty {unit, select, Cycle{cycle} other{week}}} other{{count} empty {unit, select, Cycle{cycles} other{weeks}}}}',
            { unit, week, count: empty.length },
          ),
    run: () =>
      edit(
        pasteIntoWeeks(program, dayId, slot.id, copyOfSlot(slot), empty),
        t('copy {name} to the empty {unit, select, Cycle{cycles} other{weeks}}', { name, unit }),
      ),
  };
}
