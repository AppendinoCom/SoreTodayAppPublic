import { ArrowDown, ArrowLeftRight, ArrowUp, Pencil } from 'lucide-react';
import { useState, type ReactNode } from 'react';
import type { PlanUnit } from './planUnit';
import { newId, type RoutineDocument, type SlotDocument } from './model';
import { removeSlot, routineSlots, type DayEdit } from './routine';
import { useEffortShown } from '../prefs/EffortShown';
import { usePercentWords } from './PercentLoads';
import { describeSets, slotSetCounts } from './sets';
import { duplicateSlot } from './slotMoves';
import { Menu, type MenuItem } from '../ui/Menu';
import { supersetMenu, supersetText } from './supersetMenu';
import { SupersetRounds } from './SupersetRounds';
import {
  canMoveByOne,
  firstAfter,
  joinWithNext,
  moveByOne,
  slotBlocks,
  supersetOf,
  takeOutOfSuperset,
  type SlotBlock,
} from './supersets';
import { t } from '../text/text';

interface SlotListProps {
  routine: RoutineDocument;
  onChange: DayEdit;
  onEditSlot: (slot: SlotDocument) => void;
  onReplaceSlot: (slot: SlotDocument) => void;
  /** Picks another exercise for the superset the given one is in. */
  onAddToSuperset: (slot: SlotDocument) => void;
  exerciseName: (id: string) => string;
  /** What the weeks of its program are called. */
  unit?: PlanUnit | undefined;
  /** What else can be done with an exercise where it stands, such as moving it to another day. */
  more?: ((slot: SlotDocument) => MenuItem[]) | undefined;
  /** The same for a whole superset. */
  moreOfSuperset?: ((members: readonly SlotDocument[]) => MenuItem[]) | undefined;
}

function SlotIconButton({
  label,
  icon,
  onClick,
  disabled = false,
}: {
  label: string;
  icon: ReactNode;
  onClick: () => void;
  disabled?: boolean | undefined;
}) {
  return (
    <button
      type="button"
      className="btn btn-ghost btn-icon"
      title={label}
      aria-label={label}
      disabled={disabled}
      onClick={onClick}
    >
      {icon}
    </button>
  );
}

type RowActions = Pick<SlotListProps, 'routine' | 'exerciseName' | 'onChange' | 'more'> & {
  slot: SlotDocument;
  name: string;
};

function SlotEditButtons({
  slot,
  onEditSlot,
  onReplaceSlot,
}: {
  slot: SlotDocument;
  onEditSlot: (slot: SlotDocument) => void;
  onReplaceSlot: (slot: SlotDocument) => void;
}) {
  return (
    <>
      <SlotIconButton
        label={t('Edit sets')}
        icon={<Pencil size={15} />}
        onClick={() => onEditSlot(slot)}
      />
      <SlotIconButton
        label={t('Replace exercise')}
        icon={<ArrowLeftRight size={15} />}
        onClick={() => onReplaceSlot(slot)}
      />
    </>
  );
}

function SlotPlaceButtons({ routine, slot, name, exerciseName, onChange, more }: RowActions) {
  const inOne = supersetOf(routine, slot.id).length > 0;
  const next = inOne ? null : firstAfter(routine, slot.id);
  const move = (by: 1 | -1) => onChange(moveByOne(slot.id, by), t('move {name}', { name }));
  const superset: MenuItem[] = inOne
    ? [
        {
          label: t('Take out of the superset'),
          onSelect: () =>
            onChange(takeOutOfSuperset(slot.id), t('take {name} out of the superset', { name })),
        },
      ]
    : [];
  if (next)
    superset.push({
      label: t('Superset with {name}', { name: exerciseName(next.exercise ?? '') }),
      onSelect: () => onChange(joinWithNext(slot.id, next.id), t('superset {name}', { name })),
    });
  const items: MenuItem[] = [
    {
      label: t('Duplicate'),
      onSelect: () => onChange(duplicateSlot(slot.id, newId()), t('duplicate {name}', { name })),
    },
    ...superset,
    ...(more?.(slot) ?? []),
    {
      ...{ label: t('Remove'), danger: true, ruled: true },
      onSelect: () => onChange((day) => removeSlot(day, slot.id), t('remove {name}', { name })),
    },
  ];
  return (
    <>
      <SlotIconButton
        label={t('Move up')}
        icon={<ArrowUp size={15} />}
        disabled={!canMoveByOne(routine, slot.id, -1)}
        onClick={() => move(-1)}
      />
      <SlotIconButton
        label={t('Move down')}
        icon={<ArrowDown size={15} />}
        disabled={!canMoveByOne(routine, slot.id, 1)}
        onClick={() => move(1)}
      />
      <Menu label={t('Actions for {name}', { name })} items={items} />
    </>
  );
}

/** "Weeks 1, 2 only · 3 × 8 · 2 warm-ups · 1 intensity · “Slow”". */
function slotFacts(slot: SlotDocument, unit: PlanUnit, sets: string): string {
  const { warmups, intensity } = slotSetCounts(slot);
  return [
    slot.weeks &&
      t(
        '{count, plural, one{{unit, select, Cycle{Cycle} other{Week}} {weeks} only} other{{unit, select, Cycle{Cycles} other{Weeks}} {weeks} only}}',
        { count: slot.weeks.length, unit, weeks: slot.weeks.join(', ') },
      ),
    sets,
    warmups > 0 &&
      t('{count, plural, one{{count} warm-up} other{{count} warm-ups}}', { count: warmups }),
    intensity > 0 && t('{count} intensity', { count: intensity }),
    slot.note && t('“{note}”', { note: slot.note }),
  ]
    .filter(Boolean)
    .join(' · ');
}

function SlotRow({
  routine,
  slot,
  index,
  exerciseName,
  onChange,
  onEditSlot,
  onReplaceSlot,
  unit = 'Week',
  more,
}: Omit<SlotListProps, 'onAddToSuperset'> & { slot: SlotDocument; index: number }) {
  const name = exerciseName(slot.exercise ?? '');
  const effort = useEffortShown();
  const percent = usePercentWords(exerciseName);
  return (
    <li className="flex flex-wrap items-center gap-3 border-b border-divider py-2.5 last:border-b-0">
      <span className="grid h-7 w-7 shrink-0 place-items-center rounded-full bg-seg font-mono text-xs text-mu lg:w-5 lg:place-items-center lg:justify-items-start lg:bg-transparent">
        {index + 1}
      </span>
      {/* On a narrow phone the buttons go under the text, which has the room to be read. */}
      <div className="min-w-0 flex-1 basis-48">
        <p className="truncate text-card-title-sm">{name}</p>
        <p className="mt-0.5 line-clamp-2 text-secondary text-mu lg:line-clamp-1">
          {slotFacts(slot, unit, describeSets(slot, effort, percent))}
        </p>
      </div>
      <div className="ml-auto flex shrink-0 flex-wrap items-center gap-0.5">
        <SlotEditButtons slot={slot} onEditSlot={onEditSlot} onReplaceSlot={onReplaceSlot} />
        <SlotPlaceButtons {...{ routine, slot, name, exerciseName, onChange, more }} />
      </div>
    </li>
  );
}

/** Opens the rounds of the superset an exercise is in. */
type OnRounds = (slotId: string) => void;

/** A superset as one row: what it comes to, all that is done with it whole, then its exercises. */
function SupersetRow({
  block,
  onRounds,
  children,
  ...list
}: SlotListProps & { block: SlotBlock; onRounds: () => void; children: ReactNode }) {
  const { routine, onChange, exerciseName, onAddToSuperset, moreOfSuperset } = list;
  const members = block.slots;
  const items = supersetMenu({
    day: routine,
    members,
    nameOf: (slot) => exerciseName(slot.exercise ?? ''),
    edit: onChange,
    onRounds,
    onAdd: () => onAddToSuperset(members[0]!),
    more: moreOfSuperset?.(members),
  });
  return (
    <li className="border-b border-divider py-2.5 last:border-b-0">
      <div className="flex items-center gap-2 text-secondary text-mu">
        <button type="button" className="link min-w-0 text-left" onClick={onRounds}>
          {t('Superset')} · {supersetText(members)}
        </button>
        <span className="ml-auto">
          <Menu label={t('Actions for the superset')} items={items} />
        </span>
      </div>
      <ul className="border-l-2 border-line-strong pl-3">{children}</ul>
    </li>
  );
}

/** The rows of a day: its exercises, a superset as one of them. */
export function SlotRows({ onRounds, ...props }: SlotListProps & { onRounds: OnRounds }) {
  const { routine } = props;
  if (routineSlots(routine).length === 0) {
    return <p className="py-6 text-body-sm text-mu">{t('No exercises yet. Add the first one.')}</p>;
  }
  return (
    <ul>
      {slotBlocks(routine).map((block) => {
        const rows = block.slots.map((slot, at) => (
          <SlotRow key={slot.id} {...props} slot={slot} index={block.start + at} />
        ));
        const first = block.slots[0]!;
        if (rows.length === 1) return rows[0];
        return (
          <SupersetRow
            key={`superset-${first.id}`}
            {...{ ...props, block }}
            onRounds={() => onRounds(first.id)}
          >
            {rows}
          </SupersetRow>
        );
      })}
    </ul>
  );
}

/** The exercises of a day on the phone, and the rounds of the superset picked there. */
export function SlotList(props: SlotListProps) {
  const { routine, exerciseName, onChange } = props;
  const [roundsOf, setRoundsOf] = useState<string | null>(null);
  return (
    <>
      <SlotRows {...props} onRounds={setRoundsOf} />
      {roundsOf !== null && (
        <SupersetRounds
          day={routine}
          slotId={roundsOf}
          nameOf={(slot) => exerciseName(slot.exercise ?? '')}
          onChange={onChange}
          onClose={() => setRoundsOf(null)}
        />
      )}
    </>
  );
}
