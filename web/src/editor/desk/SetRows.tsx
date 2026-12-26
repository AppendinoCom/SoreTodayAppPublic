import { Plus, X } from 'lucide-react';
import type { ReactNode } from 'react';
import { useEffortShown } from '../../prefs/EffortShown';
import { cn } from '../../ui/cn';
import { useSlotLoad } from '../PercentLoads';
import type { PlannedSet, SlotDocument } from '../model';
import { slotSets } from '../sets';
import { addSet, patchSetAt, removeSetAt, type SetGroup, type SlotChange } from '../slotPatches';
import { FieldCell } from './FieldCell';
import { EFFORT, PERCENT, REPS, REST, type SetField } from './setFields';
import { t, tc } from '../../text/text';

type OnChange = (change: SlotChange, what: string) => void;

function RowFrame({
  mark,
  removeLabel,
  onRemove,
  isTall = false,
  children,
  className,
}: {
  mark: string;
  /** Notes stand under some of its fields, so the fields keep to the top. */
  isTall?: boolean;
  removeLabel: string;
  onRemove: () => void;
  children: ReactNode;
  className: string;
}) {
  return (
    <li className={cn('grid py-[3px]', isTall ? 'items-start' : 'items-center', className)}>
      <span className={cn('truncate text-xs text-li', isTall && 'pt-1.5')} title={mark}>
        {mark}
      </span>
      {children}
      <button
        type="button"
        className="btn btn-ghost order-4 p-1"
        aria-label={removeLabel}
        title={removeLabel}
        onClick={onRemove}
      >
        <X size={13} />
      </button>
    </li>
  );
}

function AddSet({ label, onClick }: { label: string; onClick: () => void }) {
  return (
    <button type="button" className="btn btn-ghost btn-sm ml-auto px-1.5 py-0.5" onClick={onClick}>
      <Plus size={13} /> {label}
    </button>
  );
}

const PLAIN_GRID = {
  warmups: 'gap-1.5 grid-cols-[14px_minmax(0,1fr)_92px_54px_22px]',
  working: 'gap-1.5 grid-cols-[14px_minmax(0,1fr)_minmax(0,0.8fr)_58px_22px]',
  /** Working sets where effort is not tracked. */
  plain: 'gap-1.5 grid-cols-[14px_minmax(0,1fr)_58px_22px]',
  percent: 'gap-1 grid-cols-[14px_minmax(0,1fr)_62px_36px_50px_22px]',
  plainPercent: 'gap-1.5 grid-cols-[14px_minmax(0,1fr)_minmax(0,1fr)_58px_22px]',
};

type PlainGroup = Extract<SetGroup, 'warmups' | 'working'>;

interface GroupTexts {
  heading: string;
  add: string;
  named: (number: number) => string;
  /** Said by the button, and by Undo. */
  removeLabel: (number: number) => string;
  remove: (number: number) => string;
  change: (number: number) => string;
}

const TEXTS: Record<PlainGroup, GroupTexts> = {
  warmups: {
    heading: t('Warm-up'),
    add: t('add a warm-up set'),
    named: (number) => t('warm-up set {number}', { number }),
    removeLabel: (number) => t('Remove warm-up set {number}', { number }),
    remove: (number) => t('remove warm-up set {number}', { number }),
    change: (number) => t('change warm-up set {number}', { number }),
  },
  working: {
    heading: t('Working sets'),
    add: t('add a set'),
    named: (number) => t('set {number}', { number }),
    removeLabel: (number) => t('Remove set {number}', { number }),
    remove: (number) => t('remove set {number}', { number }),
    change: (number) => t('change set {number}', { number }),
  },
};

function PlainHeading({ group, onChange }: { group: PlainGroup; onChange: OnChange }) {
  return (
    <h3 className="desk-label">
      {TEXTS[group].heading}
      <AddSet
        label={t('Add set')}
        onClick={() =>
          onChange(
            addSet(group, { type: group === 'warmups' ? 'warmup' : 'working' }),
            TEXTS[group].add,
          )
        }
      />
    </h3>
  );
}

/** The warm-up or the working sets of an exercise, any of them changed or taken out. */
function PlainSets({
  slot,
  group,
  fields,
  grid,
  isTall = false,
  startsAt,
  extra,
  onChange,
}: {
  slot: SlotDocument;
  group: PlainGroup;
  fields: readonly SetField[];
  grid: keyof typeof PLAIN_GRID;
  isTall?: boolean;
  /** The field of the first set the lifter goes on in, when it has just been opened. */
  startsAt?: string | undefined;
  extra?: (set: PlannedSet, index: number) => ReactNode;
  onChange: OnChange;
}) {
  const texts = TEXTS[group];
  const sets = slotSets(slot)[group];
  return (
    <>
      <PlainHeading group={group} onChange={onChange} />
      <ul>
        {sets.map((set, index) => (
          <RowFrame
            key={index}
            mark={String(index + 1)}
            removeLabel={texts.removeLabel(index + 1)}
            onRemove={() => onChange(removeSetAt(group, index), texts.remove(index + 1))}
            isTall={isTall}
            className={PLAIN_GRID[grid]}
          >
            {fields.map((field, at) => (
              <span key={field.key} className={at === fields.length - 1 ? 'order-3' : 'order-1'}>
                <FieldCell
                  set={set}
                  field={field}
                  about={texts.named(index + 1)}
                  autoFocus={index === 0 && field.key === startsAt}
                  onPatch={(patch) =>
                    onChange(patchSetAt(group, index, patch), texts.change(index + 1))
                  }
                />
              </span>
            ))}
            {extra && <span className="order-2">{extra(set, index)}</span>}
          </RowFrame>
        ))}
      </ul>
    </>
  );
}

const EFFORTS = [
  { value: '', label: t('Load') },
  { value: 'empty bar', label: t('Empty bar') },
  { value: 'light', label: tc('weight', 'Light') },
  { value: 'moderate', label: t('Moderate') },
  { value: 'heavy', label: t('Heavy') },
];

interface RowsProps {
  slot: SlotDocument;
  /** The sets have a field for the percentage of the maximum. */
  inPercent: boolean;
  onChange: OnChange;
}

/** How heavy a warm-up is, in a word. */
function LoadWord({
  set,
  index,
  onChange,
}: {
  set: PlannedSet;
  index: number;
  onChange: OnChange;
}) {
  return (
    <select
      className="cell-field cell-field-boxed cell-select"
      aria-label={t('Load of warm-up set {number}', { number: index + 1 })}
      value={set.intensity ?? ''}
      onChange={(event) =>
        onChange(
          patchSetAt('warmups', index, { intensity: event.target.value || null }),
          TEXTS.warmups.change(index + 1),
        )
      }
    >
      {EFFORTS.map((effort) => (
        <option key={effort.value} value={effort.value}>
          {effort.label}
        </option>
      ))}
    </select>
  );
}

/** A warm-up has one load: the word it was given, or else a percentage once those are open. */
export function WarmupRows({ slot, inPercent, onChange }: RowsProps) {
  const { weightOf } = useSlotLoad(slot);
  return (
    <PlainSets
      {...{ slot, onChange }}
      group="warmups"
      grid="warmups"
      fields={[REPS, REST]}
      isTall={inPercent}
      extra={(set, index) =>
        inPercent && (set.percent || !set.intensity) ? (
          <FieldCell
            set={set}
            field={PERCENT(weightOf)}
            about={TEXTS.warmups.named(index + 1)}
            onPatch={(patch) =>
              onChange(patchSetAt('warmups', index, patch), TEXTS.warmups.change(index + 1))
            }
          />
        ) : (
          <LoadWord {...{ set, index, onChange }} />
        )
      }
    />
  );
}

export function WorkingRows({
  slot,
  inPercent,
  startsHere,
  onChange,
}: RowsProps & {
  /** The percentages have just been opened, so typing goes on in the first one. */
  startsHere: boolean;
}) {
  const effort = useEffortShown();
  const { weightOf } = useSlotLoad(slot);
  const fields = [
    REPS,
    ...(inPercent ? [PERCENT(weightOf)] : []),
    ...(effort ? [EFFORT(effort)] : []),
    REST,
  ];
  const grid = effort ? (inPercent ? 'percent' : 'working') : inPercent ? 'plainPercent' : 'plain';
  return (
    <PlainSets
      {...{ slot, fields, grid, onChange }}
      group="working"
      isTall={inPercent}
      startsAt={startsHere ? 'percent' : undefined}
    />
  );
}
