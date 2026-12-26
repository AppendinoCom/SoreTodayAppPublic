import { GripVertical } from 'lucide-react';
import { Fragment, useEffect, useRef } from 'react';
import { ExerciseThumb } from '../../catalog/ExercisePicture';
import { muscleWord } from '../../catalog/shownWords';
import { cn } from '../../ui/cn';
import { Menu, type MenuItem } from '../../ui/Menu';
import type { SlotDocument } from '../model';
import { maxExerciseOf, usesPercent } from '../percent';
import { routineSlots } from '../routine';
import { programTechniques } from '../techniques';
import { moveItems } from '../supersetMenu';
import { firstAfter, slotBlocks, supersetOf } from '../supersets';
import { sendSlotToDay, slotActions } from './deskActions';
import { beginDrag } from '../../ui/dropPlace';
import { moveOverCells } from './gridKeys';
import {
  intensityOf,
  PrescriptionCells,
  PrescriptionHeads,
  useCellColumns,
} from './PrescriptionCells';
import { SupersetRow } from './SupersetRow';
import { useDesk, type Desk } from './useDesk';
import { DROP_EDGE, useRowDrop } from './useRowDrop';
import { t } from '../../text/text';

function rowMenu(desk: Desk, slot: SlotDocument, onReplace: () => void): MenuItem[] {
  const actions = slotActions(desk, slot);
  const inOne = supersetOf(desk.day, slot.id).length > 0;
  // A whole superset is joined with the next one from its own row.
  const next = inOne ? undefined : firstAfter(desk.day, slot.id);
  const otherDays = desk.program.days.filter((day) => day.id !== desk.dayId);
  return [
    { label: t('Duplicate'), onSelect: actions.duplicate },
    { label: t('Replace…'), onSelect: onReplace },
    ...(desk.weekCount > 1
      ? [
          {
            label: t('Across {unit, select, Cycle{cycles} other{weeks}}', { unit: desk.unit }),
            onSelect: () => {
              desk.select(slot.id);
              desk.setAcross(true);
            },
          },
        ]
      : []),
    ...(next
      ? [
          {
            label: t('Superset with {name}', { name: desk.nameOf(next) }),
            onSelect: () => actions.join(next.id),
          },
        ]
      : []),
    ...(inOne ? [{ label: t('Take out of the superset'), onSelect: actions.leave }] : []),
    ...moveItems(desk.day, slot.id, actions.move),
    ...otherDays.map((day) => ({
      label: t('Move to {day}', { day: day.name }),
      onSelect: () => sendSlotToDay(desk, slot.id, day.id),
    })),
    { label: t('Remove'), danger: true, ruled: true, onSelect: actions.remove },
  ];
}

function ExerciseCell({ slot, inPercent }: { slot: SlotDocument; inPercent: boolean }) {
  const desk = useDesk();
  const exercise = desk.exerciseOf(slot);
  const intensity = intensityOf(slot, programTechniques(desk.program));
  const only =
    slot.weeks && desk.weekCount > slot.weeks.length
      ? t('Not in every {unit, select, Cycle{cycle} other{week}}', { unit: desk.unit })
      : '';
  const facts = [
    (exercise?.primary_muscles ?? []).map(muscleWord).join(', '),
    usesPercent(slot) && maxExerciseOf(slot) !== slot.exercise
      ? t('1RM of {name}', { name: desk.catalog.nameOf(maxExerciseOf(slot)) })
      : '',
    only,
  ];
  return (
    <button
      type="button"
      className="flex w-full min-w-0 items-center gap-2.5 rounded-control text-left outline-none focus-visible:ring-2 focus-visible:ring-ac"
      onClick={() => {
        desk.select(slot.id);
        desk.setDetailOpen(true);
      }}
    >
      <ExerciseThumb exercise={exercise} />
      <span className="min-w-0">
        <span className="block truncate font-medium" title={desk.nameOf(slot)}>
          {desk.nameOf(slot)}
        </span>
        <span className="block truncate text-xs text-mu">
          {facts.filter(Boolean).join(' · ')}
          {intensity && (
            <span className={inPercent ? '@min-[690px]:hidden' : '@min-[600px]:hidden'}>
              {facts.some(Boolean) && ' · '}
              {intensity}
            </span>
          )}
        </span>
      </span>
    </button>
  );
}

/** Brings the row into view where the day opens on an exercise far down. */
function useSeenAtFirst(picked: boolean) {
  const row = useRef<HTMLTableRowElement>(null);
  useEffect(() => {
    if (picked) row.current?.scrollIntoView?.({ block: 'nearest' });
  }, []);
  return row;
}

/** What the row is dragged by; a line down it says that the exercise is in a superset. */
function GripCell({ slot, name }: { slot: SlotDocument; name: string }) {
  const desk = useDesk();
  const inOne = supersetOf(desk.day, slot.id).length > 0;
  return (
    <td
      className={cn('w-5 text-li', inOne && 'shadow-[inset_2px_0_0_var(--line-strong)]')}
      draggable
      title={t('Drag to move')}
      onDragStart={(event) => {
        beginDrag(event, name);
        desk.setDrag({ kind: 'slot', slotId: slot.id });
      }}
      onDragEnd={() => desk.setDrag(null)}
    >
      <GripVertical size={14} className="ml-1 cursor-grab" aria-hidden />
    </td>
  );
}

function SlotRow({
  slot,
  row,
  inPercent,
  onReplace,
}: {
  slot: SlotDocument;
  row: number;
  /** Some exercise of the day is planned in percentages. */
  inPercent: boolean;
  onReplace: (slot: SlotDocument) => void;
}) {
  const desk = useDesk();
  const { edge, handlers } = useRowDrop(slot.id);
  const name = desk.nameOf(slot);
  const picked = desk.slotId === slot.id;
  return (
    <tr
      ref={useSeenAtFirst(picked)}
      {...handlers}
      aria-current={picked || undefined}
      className={cn(
        'border-b border-line hover:bg-hover',
        picked && 'bg-acl hover:bg-acl',
        edge && DROP_EDGE[edge],
      )}
      onFocus={() => !picked && desk.select(slot.id)}
    >
      <GripCell slot={slot} name={name} />
      <td className="max-w-0 py-1.5 pl-1.5 pr-3">
        <ExerciseCell slot={slot} inPercent={inPercent} />
      </td>
      <PrescriptionCells
        slot={slot}
        row={row}
        about={name}
        techniques={programTechniques(desk.program)}
        inPercent={inPercent}
        onChange={(change, what) =>
          desk.editSlot(slot.id, change, t('change {what} of {name}', { what, name }))
        }
      />
      <td className="w-9 text-right">
        <Menu
          label={t('Actions for {name}', { name })}
          items={rowMenu(desk, slot, () => onReplace(slot))}
          className="btn btn-ghost p-1"
        />
      </td>
    </tr>
  );
}

/**
 * The exercises of the open day. The figures are typed where they stand: Tab goes on, the arrows
 * walk the cells, a grip drags a row within the day or onto another day of the plan.
 */
export function DayTable({
  onReplace,
  onJoin,
  onRounds,
}: {
  onReplace: (slot: SlotDocument) => void;
  /** Picks another exercise for the superset the given one is in. */
  onJoin: (slot: SlotDocument) => void;
  onRounds: (slotId: string) => void;
}) {
  const { day } = useDesk();
  const slots = routineSlots(day);
  const inPercent = slots.some(usesPercent);
  const columns = useCellColumns(inPercent);
  return (
    <div className="@container">
      <table
        className="w-full table-fixed border-collapse text-[13.5px] tabular-nums"
        aria-label={t('Exercises of {name}', { name: day.name })}
        onKeyDown={(event) => moveOverCells(event, { rows: slots.length, columns })}
      >
        <thead>
          <tr className="border-b border-line">
            <th className="w-5" aria-label={t('Order')} />
            <th scope="col" className="desk-th pl-1.5">
              {t('Exercise')}
            </th>
            <PrescriptionHeads inPercent={inPercent} />
            <th className="w-9" aria-label={t('Actions')} />
          </tr>
        </thead>
        <tbody>
          {slotBlocks(day).map(({ start, slots: members }) => (
            <Fragment key={members[0]!.id}>
              {members.length > 1 && <SupersetRow {...{ members, inPercent, onRounds, onJoin }} />}
              {members.map((slot, at) => (
                <SlotRow key={slot.id} row={start + at} {...{ slot, inPercent, onReplace }} />
              ))}
            </Fragment>
          ))}
        </tbody>
      </table>
    </div>
  );
}
