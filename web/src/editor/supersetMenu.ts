import type { MenuItem } from '../ui/Menu';
import type { RoutineDocument, SlotDocument } from './model';
import type { DayEdit } from './routine';
import {
  canMoveByOne,
  firstAfter,
  joinWithNext,
  moveBlockBy,
  removeSuperset,
  roundCount,
  roundRest,
  slotBlocks,
  unlinkSuperset,
} from './supersets';
import { formatClock } from '../lib/format';
import { t } from '../text/text';

/** "3 rounds · rest 1:30": what a superset comes to; `saysWhen` adds when the rest is. */
export function supersetText(members: readonly SlotDocument[], saysWhen = false): string {
  const rounds = roundCount(members);
  const rest = roundRest(members);
  const count = t('{count, plural, one{{count} round} other{{count} rounds}}', { count: rounds });
  if (rest === null) return count;
  const time = formatClock(rest);
  return `${count} · ${saysWhen ? t('rest {time} after each round', { time }) : t('rest {time}', { time })}`;
}

/** Everything done with a superset as a whole, in the app's words. */
export function supersetMenu({
  day,
  members,
  nameOf,
  edit,
  onRounds,
  onAdd,
  more = [],
}: {
  day: RoutineDocument;
  members: readonly SlotDocument[];
  nameOf: (slot: SlotDocument) => string;
  edit: DayEdit;
  onRounds: () => void;
  onAdd: () => void;
  /** What else can be done with it where it stands, such as moving it to another day. */
  more?: readonly MenuItem[] | undefined;
}): MenuItem[] {
  const first = members[0]!;
  const last = members.at(-1)!;
  const next = firstAfter(day, first.id);
  const blocks = slotBlocks(day);
  const isAt = (end: 0 | -1) => blocks.at(end)?.slots[0]?.id === first.id;
  const move = (by: 1 | -1) => edit(moveBlockBy(first.id, by), t('move the superset'));
  return [
    { label: t('Edit sets by round…'), onSelect: onRounds },
    { label: t('Add exercise to superset…'), onSelect: onAdd },
    ...(next
      ? [
          {
            label: t('Superset with {name}', { name: nameOf(next) }),
            onSelect: () =>
              edit(joinWithNext(last.id, next.id), t('superset {name}', { name: nameOf(next) })),
          },
        ]
      : []),
    { label: t('Move up'), ruled: true, disabled: isAt(0), onSelect: () => move(-1) },
    { label: t('Move down'), disabled: isAt(-1), onSelect: () => move(1) },
    ...more,
    {
      label: t('Unlink'),
      ruled: true,
      onSelect: () => edit(unlinkSuperset(first.id), t('unlink the superset')),
    },
    {
      label: t('Remove superset'),
      danger: true,
      onSelect: () => edit(removeSuperset(first.id), t('remove the superset')),
    },
  ];
}

/** The items that move an exercise by one: within its superset, or over a whole row. */
export const moveItems = (
  day: RoutineDocument,
  slotId: string,
  move: (by: 1 | -1) => void,
): MenuItem[] => [
  {
    label: t('Move up'),
    ruled: true,
    disabled: !canMoveByOne(day, slotId, -1),
    onSelect: () => move(-1),
  },
  { label: t('Move down'), disabled: !canMoveByOne(day, slotId, 1), onSelect: () => move(1) },
];
