import {
  ArrowDown,
  ArrowUp,
  Copy,
  Download,
  FolderInput,
  GripVertical,
  Share,
  Trash2,
} from 'lucide-react';
import type { HTMLAttributes } from 'react';
import { Link } from 'react-router-dom';
import type { Routine } from '../../api/types';
import { slotWorkSets } from '../../editor/sets';
import { StartButton } from '../../live/start/StartButton';
import type { ShareTarget } from '../../sharing/shareApi';
import { DataTable, type Column } from '../../ui/DataTable';
import { Menu, type MenuItem } from '../../ui/Menu';
import { dayString, formatPastDay } from '../../lib/format';
import { routinePlanPath } from '../../programs/paths';
import type { ShelfDrag } from './useShelfDrag';
import { countOfExercises, countOfSets } from '../../text/counts';
import { routineText } from '../../text/planTexts';
import { t } from '../../text/text';

/** What can be done with a routine; what is left out is not offered. */
export interface RoutineActions {
  onDuplicate?: ((routine: Routine) => void) | undefined;
  onMove?: ((routine: Routine) => void) | undefined;
  /** One place up (-1) or down (1); null where it is at the end. */
  stepOf?: ((routine: Routine, by: -1 | 1) => (() => void) | null) | undefined;
  onDelete?: ((routine: Routine) => void) | undefined;
  onShare?: ((target: ShareTarget) => void) | undefined;
  /** Downloads it as a plan file. */
  onExport?: ((routine: Routine) => void) | undefined;
}

interface RowsProps extends RoutineActions {
  readOnly: boolean;
}

/** A routine with the exercises in it as one line. */
interface RoutineRow {
  routine: Routine;
  names: string;
}

/**
 * "5 exercises · 13 sets", counting every set but warm-ups and the parts of a cardio session, as the
 * app's countWorkSets; one of cardio alone has no sets to count.
 */
function describeRoutine(routine: Routine): string {
  const slots = routine.document.slots ?? [];
  const sets = slots.reduce((sum, slot) => sum + slotWorkSets(slot), 0);
  const exercises = countOfExercises(slots.length);
  return sets === 0 ? exercises : `${exercises} · ${countOfSets(sets)}`;
}

/** "Sat, Dec 12"; null for a routine never trained. */
const trainedOn = ({ last_trained_at: at }: Routine): string | null =>
  at ? formatPastDay(dayString(new Date(at))) : null;

/** The editor, or the page to read it where the plan is a coach's. */
const hrefOf = (readOnly: boolean, { id }: Routine): string =>
  readOnly ? routinePlanPath(id) : `/workouts/routines/${encodeURIComponent(id)}`;

function RoutineStart({ routine }: { routine: Routine }) {
  if ((routine.document.slots ?? []).length === 0) return null;
  return (
    <StartButton
      request={{ from: 'routine', routineId: routine.id }}
      label={t('Start')}
      className="btn btn-ghost btn-sm"
    />
  );
}

/** Starting the routine, and what else can be done with it. */
function RowActions(props: RoutineActions & { routine: Routine }) {
  return (
    <span className="relative z-[1] flex items-center justify-end gap-1">
      <RoutineStart routine={props.routine} />
      <RoutineMenu {...props} />
    </span>
  );
}

/** The places up and down in a menu, for the keyboard and for touch; nothing without `stepOf`. */
export const stepItems = (stepOf: ((by: -1 | 1) => (() => void) | null) | undefined): MenuItem[] =>
  stepOf === undefined
    ? []
    : ([-1, 1] as const).map((by) => {
        const step = stepOf(by);
        return {
          label: by === -1 ? t('Move up') : t('Move down'),
          icon: by === -1 ? <ArrowUp size={15} /> : <ArrowDown size={15} />,
          disabled: step === null,
          onSelect: () => step?.(),
        };
      });

function menuItemsOf(routine: Routine, actions: RoutineActions): MenuItem[] {
  const { onDuplicate, onMove, stepOf, onDelete, onShare, onExport } = actions;
  const share = { source: { routine_ids: [routine.id] }, name: routine.name };
  const items: (MenuItem | false | undefined)[] = [
    onDuplicate && {
      label: t('Duplicate'),
      icon: <Copy size={15} />,
      onSelect: () => onDuplicate(routine),
    },
    onMove && {
      label: t('Move to folder'),
      icon: <FolderInput size={15} />,
      onSelect: () => onMove(routine),
    },
    ...stepItems(stepOf && ((by) => stepOf(routine, by))),
    onShare && {
      label: t('Share link'),
      icon: <Share size={15} />,
      ruled: true,
      onSelect: () => onShare(share),
    },
    onExport && {
      label: t('Export'),
      icon: <Download size={15} />,
      onSelect: () => onExport(routine),
    },
    onDelete && {
      label: t('Delete'),
      icon: <Trash2 size={15} />,
      danger: true,
      ruled: true,
      onSelect: () => onDelete(routine),
    },
  ];
  return items.filter((item): item is MenuItem => Boolean(item));
}

function RoutineMenu({ routine, ...actions }: RoutineActions & { routine: Routine }) {
  const items = menuItemsOf(routine, actions);
  if (items.length === 0) return null;
  return (
    <Menu
      label={t('Options of {name}', { name: routineText(routine.name) })}
      items={items}
      className="btn btn-ghost btn-icon text-mu"
    />
  );
}

/** The app's routine card, below `lg`: name, what is in it, and the exercises in one line. */
function RoutineCard({ row, readOnly, ...actions }: RowsProps & { row: RoutineRow }) {
  const { routine, names } = row;
  const trained = trainedOn(routine);
  const body = (
    <>
      <p className="truncate text-card-title">{routineText(routine.name)}</p>
      <p className="mt-0.5 truncate text-caption text-mu">{describeRoutine(routine)}</p>
      {names && <p className="mt-1 truncate text-secondary text-mu">{names}</p>}
      {trained && (
        <p className="mt-0.5 truncate text-caption text-mu">
          {t('Last trained {day}', { day: trained })}
        </p>
      )}
    </>
  );
  return (
    <li className="card flex min-w-0 items-center gap-2 p-1.5">
      <Link
        to={hrefOf(readOnly, routine)}
        className="min-w-0 flex-1 rounded-[18px] px-3 py-2.5 hover:bg-seg"
      >
        {body}
      </Link>
      <RowActions routine={routine} {...actions} />
    </li>
  );
}

function routineColumns(actions: RoutineActions): Column<RoutineRow>[] {
  return [
    {
      key: 'name',
      header: t('Routine'),
      width: 'w-[26%]',
      className: 'truncate font-medium',
      cell: ({ routine }) => routineText(routine.name),
    },
    {
      key: 'exercises',
      header: t('Exercises'),
      className: 'truncate text-mu',
      cell: ({ names }) => names,
    },
    {
      key: 'size',
      header: t('In it'),
      width: 'w-[9.75rem] max-[960px]:hidden',
      className: 'whitespace-nowrap text-mu',
      cell: ({ routine }) => describeRoutine(routine),
    },
    {
      key: 'trained',
      header: t('Last trained'),
      width: 'w-[7.75rem]',
      className: 'whitespace-nowrap text-mu',
      cell: ({ routine }) => trainedOn(routine) ?? '–',
    },
    {
      key: 'actions',
      header: '',
      width: 'w-28',
      cell: ({ routine }) => <RowActions routine={routine} {...actions} />,
    },
  ];
}

/** What a routine or a folder is dragged by. */
export const Grip = (props: HTMLAttributes<HTMLSpanElement>) => (
  <span title={t('Drag to move')} className="flex w-6 cursor-grab py-1 text-li" {...props}>
    <GripVertical size={14} aria-hidden />
  </span>
);

/** Routines as a table on the desktop and as the app's cards below it. */
export function RoutineRows({
  label,
  routines,
  folderId,
  nameOf,
  readOnly,
  drag,
  ...actions
}: RowsProps & {
  label: string;
  routines: Routine[];
  /** The folder they are in; null for none. */
  folderId: string | null;
  nameOf: (id: string) => string;
  /** Left out where their order is not the lifter's to change. */
  drag?: ShelfDrag | undefined;
}) {
  const rows = routines.map((routine) => ({
    routine,
    names: (routine.document.slots ?? [])
      .flatMap((slot) => (slot.exercise ? [nameOf(slot.exercise)] : []))
      .join(', '),
  }));
  return (
    <>
      <DataTable
        label={label}
        // A table for each folder: their columns stand under one another whatever is in them.
        isFixed
        columns={routineColumns(actions)}
        rows={rows}
        rowKey={({ routine }) => routine.id}
        {...(drag && {
          lead: ({ routine }: RoutineRow) => (
            <Grip {...drag.grip({ kind: 'routine', id: routine.id }, routineText(routine.name))} />
          ),
          rowProps: ({ routine }: RoutineRow) => drag.onRoutine(routine.id, folderId),
        })}
        rowHref={({ routine }) => hrefOf(readOnly, routine)}
      />
      <ul className="grid gap-2.5 lg:hidden">
        {rows.map((row) => (
          <RoutineCard key={row.routine.id} row={row} readOnly={readOnly} {...actions} />
        ))}
      </ul>
    </>
  );
}
