import { Plus } from 'lucide-react';
import { useState, type DragEvent, type ReactNode } from 'react';
import { weekName as numberedWeek } from '../planUnit';
import { cn } from '../../ui/cn';
import { Menu, type MenuItem } from '../../ui/Menu';
import { Status } from '../../ui/Status';
import type { RoutineDocument } from '../model';
import { weekKindOf, weekName } from '../program';
import { resolveProgramDay, weekOf } from '../programResolve';
import {
  canDuplicateWeek,
  canMoveWeek,
  canRemoveDay,
  canRemoveWeek,
  DAY_STAYS,
  weekStays,
} from '../trained';
import { AddWeeks } from '../AddWeeks';
import { planActions, sendSlotToDay, sendSupersetToDay } from './deskActions';
import { beginDrag, overUpperHalf, placeAfterDrop } from '../../ui/dropPlace';
import { useDesk, type Desk } from './useDesk';
import { t, tc } from '../../text/text';

type Edge = 'before' | 'after' | 'into' | null;

const EDGE_CLASS: Record<Exclude<Edge, null>, string> = {
  before: 'shadow-[0_-2px_0_var(--ac)]',
  after: 'shadow-[0_2px_0_var(--ac)]',
  into: 'bg-acl text-tx',
};

interface RowDrag {
  text: string;
  onStart: () => void;
  /** Where the thing being dragged would go, or null when it does not belong here. */
  edgeOf: (event: DragEvent<HTMLElement>) => Edge;
  onDrop: (edge: Exclude<Edge, null>) => void;
}

/** A row that can be dragged and that something can be dropped on. */
function useRowDrag({ text, onStart, edgeOf, onDrop }: RowDrag) {
  const { setDrag } = useDesk();
  const [edge, setEdge] = useState<Edge>(null);
  return {
    edge,
    handlers: {
      draggable: true,
      onDragStart: (event: DragEvent<HTMLElement>) => {
        beginDrag(event, text);
        onStart();
      },
      onDragEnd: () => setDrag(null),
      onDragOver: (event: DragEvent<HTMLElement>) => {
        const next = edgeOf(event);
        setEdge(next);
        if (next) event.preventDefault();
      },
      onDragLeave: () => setEdge(null),
      onDrop: (event: DragEvent<HTMLElement>) => {
        const next = edgeOf(event);
        setEdge(null);
        setDrag(null);
        if (!next) return;
        event.preventDefault();
        onDrop(next);
      },
    },
  };
}

/** A row of the plan: opens on a click, its menu shows with the pointer or focus. */
function TreeRow({
  open,
  onOpen,
  children,
  menu,
  menuLabel,
  menuNote,
  drag,
  className,
}: {
  open: boolean;
  onOpen: () => void;
  children: ReactNode;
  menu: readonly MenuItem[];
  menuLabel: string;
  /** Why some of the menu is off. */
  menuNote?: string | undefined;
  drag: RowDrag;
  className?: string;
}) {
  const { edge, handlers } = useRowDrag(drag);
  return (
    <div {...handlers} className={cn('group relative rounded-control', edge && EDGE_CLASS[edge])}>
      <button
        type="button"
        aria-current={open || undefined}
        className={cn(
          'flex w-full items-baseline gap-2 rounded-control px-2.5 py-1.5 text-left group-hover:pr-8 group-focus-within:pr-8 text-[13.5px] text-mu outline-none hover:text-tx focus-visible:ring-2 focus-visible:ring-ac',
          className,
        )}
        onClick={onOpen}
      >
        {children}
      </button>
      <Menu
        label={menuLabel}
        items={menu}
        note={menuNote}
        className="absolute right-1 top-1 rounded-[6px] p-1 text-mu opacity-0 outline-none hover:bg-hover hover:text-tx focus-visible:opacity-100 focus-visible:ring-2 focus-visible:ring-ac group-hover:opacity-100 aria-expanded:opacity-100"
      />
    </div>
  );
}

function dayMenu(desk: Desk, dayId: string, index: number): MenuItem[] {
  const actions = planActions(desk);
  const last = desk.program.days.length - 1;
  return [
    { label: t('Duplicate day'), onSelect: () => actions.duplicateDay(dayId) },
    {
      label: t('Move up'),
      disabled: index === 0,
      onSelect: () => actions.moveDay(dayId, index - 1),
    },
    {
      label: t('Move down'),
      disabled: index === last,
      onSelect: () => actions.moveDay(dayId, index + 1),
    },
    {
      label: t('Delete day'),
      danger: true,
      ruled: true,
      disabled: last === 0 || !canRemoveDay(desk.trained, dayId),
      onSelect: () => actions.removeDay(dayId),
    },
  ];
}

function DayRow({ day, index }: { day: RoutineDocument; index: number }) {
  const desk = useDesk();
  const { program, week, dayId, drag, setDrag } = desk;
  const actions = planActions(desk);
  const count = day.slots?.length ?? 0;
  const open = day.id === dayId;
  const edgeOf = (event: DragEvent<HTMLElement>): Edge => {
    if (drag?.kind === 'slot' || drag?.kind === 'superset') return open ? null : 'into';
    if (drag?.kind !== 'day' || drag.dayId === day.id) return null;
    return overUpperHalf(event) ? 'before' : 'after';
  };
  const onDrop = (edge: Exclude<Edge, null>) => {
    if (drag?.kind === 'slot') sendSlotToDay(desk, drag.slotId, day.id);
    if (drag?.kind === 'superset') sendSupersetToDay(desk, drag.slotId, day.id);
    if (drag?.kind !== 'day') return;
    const from = program.days.findIndex((entry) => entry.id === drag.dayId);
    actions.moveDay(drag.dayId, placeAfterDrop(from, index, edge === 'before'));
  };
  return (
    <TreeRow
      open={open}
      onOpen={() => desk.open(week, day.id)}
      menuLabel={t('Actions for {name}', { name: day.name })}
      menu={dayMenu(desk, day.id, index)}
      menuNote={canRemoveDay(desk.trained, day.id) ? undefined : DAY_STAYS}
      drag={{
        text: day.name,
        onStart: () => setDrag({ kind: 'day', dayId: day.id }),
        edgeOf,
        onDrop,
      }}
      className={cn(
        (program.weeks?.length ?? 0) > 0 && 'pl-5',
        open && 'bg-raised font-medium text-tx shadow-[0_0_0_1px_var(--line)]',
      )}
    >
      <span className="min-w-0 flex-1 truncate" title={day.name}>
        {day.name}
      </span>
      <span className="shrink-0 text-xs font-normal tabular-nums text-li group-focus-within:hidden group-hover:hidden">
        {count === 0 ? tc('day', 'Rest') : count}
      </span>
    </TreeRow>
  );
}

function DayRows() {
  const desk = useDesk();
  const { program, week } = desk;
  return (
    <div className="mb-2 space-y-px">
      {program.days.map((day, index) => (
        <DayRow key={day.id} index={index} day={resolveProgramDay(program, week, day.id)} />
      ))}
      <button
        type="button"
        className={cn('btn btn-ghost btn-sm', (program.weeks?.length ?? 0) > 0 && 'ml-2.5')}
        onClick={planActions(desk).addDay}
      >
        <Plus size={14} /> {t('Add day')}
      </button>
    </div>
  );
}

const KIND = { intro: ['bl', t('Intro')], deload: ['warn', t('Deload')] } as const;

function weekMenu(desk: Desk, number: number, onSettings: (week: number) => void): MenuItem[] {
  const actions = planActions(desk);
  const { weekCount, trained } = desk;
  const { unit } = desk;
  return [
    { label: t('Name, kind and note…'), onSelect: () => onSettings(number) },
    {
      label: t('Duplicate {unit, select, Cycle{cycle} other{week}}', { unit }),
      disabled: !canDuplicateWeek(trained, number),
      onSelect: () => actions.duplicateWeek(number),
    },
    {
      label: t('Move up'),
      disabled: number === 1 || !canMoveWeek(trained, number, number - 1),
      onSelect: () => actions.moveWeek(number, number - 1),
    },
    {
      label: t('Move down'),
      disabled: number === weekCount || !canMoveWeek(trained, number, number + 1),
      onSelect: () => actions.moveWeek(number, number + 1),
    },
    weekCount === 1
      ? {
          label: t('Plan without {unit, select, Cycle{cycles} other{weeks}}', { unit }),
          ruled: true,
          onSelect: actions.flatten,
        }
      : {
          label: t('Delete {unit, select, Cycle{cycle} other{week}}', { unit }),
          danger: true,
          ruled: true,
          disabled: !canRemoveWeek(trained, number),
          onSelect: () => actions.removeWeek(number),
        },
  ];
}

/** At the end of the row: what the week is for, else the name of its block. */
function WeekMark({ week, label }: { week: ReturnType<typeof weekOf>; label: string }) {
  const kind = weekKindOf(week);
  return kind !== 'normal' ? (
    <Status
      tone={KIND[kind][0]}
      className="ml-auto text-xs group-focus-within:hidden group-hover:hidden"
    >
      {KIND[kind][1]}
    </Status>
  ) : (
    <span
      className="ml-auto min-w-0 truncate text-xs font-normal text-li group-focus-within:hidden group-hover:hidden"
      title={label}
    >
      {label}
    </span>
  );
}

function WeekRow({ number, onSettings }: { number: number; onSettings: (week: number) => void }) {
  const desk = useDesk();
  const { program, drag, setDrag, trained } = desk;
  const week = weekOf(program, number);
  const named = week.label?.trim() ?? '';
  // "Week 2 … Week 2" says nothing twice.
  const plain = [
    `week ${number}`,
    `cycle ${number}`,
    numberedWeek(desk.unit, number).toLowerCase(),
  ];
  const label = plain.includes(named.toLowerCase()) ? '' : named;
  const open = number === desk.week;
  return (
    <TreeRow
      open={open}
      onOpen={() => desk.open(number)}
      menuLabel={t('Actions for {unit, select, Cycle{cycle} other{week}} {week}', {
        unit: desk.unit,
        week: number,
      })}
      menu={weekMenu(desk, number, onSettings)}
      menuNote={canRemoveWeek(trained, number) ? undefined : weekStays(desk.unit)}
      drag={{
        text: weekName(week, number, desk.unit),
        onStart: () => setDrag({ kind: 'week', week: number }),
        edgeOf: (event) => {
          if (drag?.kind !== 'week' || drag.week === number) return null;
          const upper = overUpperHalf(event);
          const to = placeAfterDrop(drag.week, number, upper);
          if (!canMoveWeek(trained, drag.week, to)) return null;
          return upper ? 'before' : 'after';
        },
        onDrop: (edge) =>
          drag?.kind === 'week' &&
          planActions(desk).moveWeek(
            drag.week,
            placeAfterDrop(drag.week, number, edge === 'before'),
          ),
      }}
      className={cn('font-medium', open && 'text-tx')}
    >
      <span className="shrink-0">{numberedWeek(desk.unit, number)}</span>
      <WeekMark week={week} label={label} />
    </TreeRow>
  );
}

/** The weeks of the program, the open one with its days; only the days without weeks. */
export function WeekTree({ onWeekSettings }: { onWeekSettings: (week: number) => void }) {
  const desk = useDesk();
  const { program, weekCount, week } = desk;
  const note = weekCount > 0 ? weekOf(program, week).note?.trim() : undefined;
  return (
    <nav aria-label={t('{unit, select, Cycle{Cycles} other{Weeks}} and days', { unit: desk.unit })}>
      {weekCount === 0 && <DayRows />}
      {Array.from({ length: weekCount }, (_, index) => index + 1).map((number) => (
        <div key={number}>
          <WeekRow number={number} onSettings={onWeekSettings} />
          {number === week && (
            <>
              {note && (
                <p className="mb-1 line-clamp-3 px-2.5 text-xs text-mu" title={note}>
                  {note}
                </p>
              )}
              <DayRows />
            </>
          )}
        </div>
      ))}
      <AddWeeks
        unit={desk.unit}
        weekCount={weekCount}
        onAdd={planActions(desk).addWeeks}
        className="btn btn-ghost btn-sm mt-1"
      />
    </nav>
  );
}
