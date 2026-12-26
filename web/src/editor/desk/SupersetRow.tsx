import { GripVertical } from 'lucide-react';
import { beginDrag } from '../../ui/dropPlace';
import { cn } from '../../ui/cn';
import { Menu } from '../../ui/Menu';
import type { SlotDocument } from '../model';
import { supersetMenu, supersetText } from '../supersetMenu';
import { sendSupersetToDay } from './deskActions';
import { RowText } from './PrescriptionCells';
import { useDesk } from './useDesk';
import { DROP_EDGE, useRowDrop } from './useRowDrop';
import { t } from '../../text/text';

/** The heading of a superset over its exercises: dragged and changed as a whole. */
export function SupersetRow({
  members,
  inPercent,
  onRounds,
  onJoin,
}: {
  members: readonly SlotDocument[];
  inPercent: boolean;
  onRounds: (slotId: string) => void;
  onJoin: (slot: SlotDocument) => void;
}) {
  const desk = useDesk();
  const first = members[0]!;
  const { edge, handlers } = useRowDrop(first.id, true);
  const items = supersetMenu({
    ...{ day: desk.day, members, nameOf: desk.nameOf, edit: desk.editDay },
    onRounds: () => onRounds(first.id),
    onAdd: () => onJoin(first),
    more: desk.program.days
      .filter((day) => day.id !== desk.dayId)
      .map(({ id, name }) => ({
        label: t('Move to {day}', { day: name }),
        onSelect: () => sendSupersetToDay(desk, first.id, id),
      })),
  });
  return (
    <tr {...handlers} className={cn('text-xs text-mu', edge && DROP_EDGE[edge])}>
      <td
        className="w-5 text-li shadow-[inset_2px_0_0_var(--line-strong)]"
        draggable
        title={t('Drag to move the superset')}
        onDragStart={(event) => {
          beginDrag(event, t('Superset'));
          desk.setDrag({ kind: 'superset', slotId: first.id });
        }}
        onDragEnd={() => desk.setDrag(null)}
      >
        <GripVertical size={14} className="ml-1 cursor-grab" aria-hidden />
      </td>
      {/* The words run on over the empty cells beside it. */}
      <td className="max-w-0 whitespace-nowrap py-1 pl-1.5">
        <button type="button" className="link" onClick={() => onRounds(first.id)}>
          {t('Superset')}
        </button>{' '}
        · {supersetText(members, true)}
      </td>
      <RowText inPercent={inPercent}>{''}</RowText>
      <td className="w-9 text-right">
        <Menu label={t('Actions for the superset')} items={items} className="btn btn-ghost p-1" />
      </td>
    </tr>
  );
}
