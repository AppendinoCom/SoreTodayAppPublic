import { Check, Copy, MoreVertical, Trash2 } from 'lucide-react';
import type { CSSProperties, KeyboardEvent, ReactNode } from 'react';
import type { LiveExercise, LiveSet } from '../../../api/types';
import { formatClock } from '../../../lib/format';
import {
  asksEffort,
  hintsOf,
  shownValues,
  type SetField as Field,
} from '../../../live/sets/setEntry';
import { setAfter } from '../../../live/sets/sections';
import { setPercentText } from '../../../live/sets/setPercent';
import { detailText, doneText, setName, setTag, targetText } from '../../../live/sets/setText';
import { currentLine, isWarmup, rowKey } from '../../../live/types';
import type { TypedSet } from '../../../live/outbox/typedSets';
import { RecordMark } from '../../../stats/RecordMark';
import { cn } from '../../../ui/cn';
import { Menu, type MenuItem } from '../../../ui/Menu';
import { useDesktop } from '../../../ui/useDesktop';
import { useLivePage } from '../livePageContext';
import { SetField } from './SetField';
import { focusBeside, focusSet } from './setFocus';
import { TipLine } from './TipLine';
import { t } from '../../../text/text';

type FieldKey = KeyboardEvent<HTMLInputElement | HTMLSelectElement>;

/** Logging, taking back and moving on, by the mouse and by the keyboard. */
function useRowActions(exercise: LiveExercise, line: LiveSet) {
  const { workout, training, choose, show } = useLivePage();
  const { exercises } = workout;
  const goOn = (open: string | null, byKeyboard: boolean) => {
    const partner = open === null ? undefined : exercises.find((each) => each.key === open);
    const next = partner && currentLine(partner);
    const target = partner && next ? { exercise: partner, line: next } : null;
    if (target) choose(target.exercise.key);
    if (target && !byKeyboard) show(target.exercise.key);
    if (!byKeyboard) return;
    const to = target ?? setAfter(exercises, exercise, line);
    if (to) focusSet(rowKey(to.exercise.key, to.line));
  };
  const toggle = (byKeyboard: boolean) => {
    if (line.logged !== null) return training.untick(exercise, line);
    const done = training.tick(exercise, line);
    if (done) goOn(done.open, byKeyboard);
  };
  const onKeyDown = (event: FieldKey) => {
    if (event.nativeEvent.isComposing || event.altKey || event.ctrlKey || event.metaKey) return;
    const isList = event.currentTarget instanceof HTMLSelectElement;
    const step = isList ? undefined : { ArrowDown: 1 as const, ArrowUp: -1 as const }[event.key];
    if (step !== undefined) focusBeside(event.currentTarget, step);
    else if (event.key !== 'Enter') return;
    else if (line.logged === null) toggle(true);
    else goOn(null, true);
    event.preventDefault();
  };
  return { toggle, onKeyDown };
}

function RowMenu({
  exercise,
  line,
  name,
  addable,
  className,
  children,
}: {
  exercise: LiveExercise;
  line: LiveSet;
  name: string;
  addable: LiveSet['type'] | null;
  className: string;
  children: ReactNode;
}) {
  const { training } = useLivePage();
  const items: MenuItem[] = [
    ...(addable === line.type
      ? [
          {
            label: t('Duplicate'),
            icon: <Copy size={14} />,
            onSelect: () => training.addSet(exercise, line.type, line),
          },
        ]
      : []),
    {
      label: t('Remove set'),
      icon: <Trash2 size={14} />,
      danger: true,
      disabled: !line.removable,
      onSelect: () => training.removeSet(exercise, line),
    },
  ];
  return (
    <Menu
      label={t('Options of {name}', { name })}
      items={items}
      note={line.removable ? undefined : t('The last set stays. Skip the exercise instead.')}
      className={className}
    >
      {children}
    </Menu>
  );
}

/**
 * What the plan asks and last time. The rest taken before the set stands on the same lines once it
 * is known, so no row moves under the finger while the sets are ticked.
 */
function Goal({ exercise, line }: { exercise: LiveExercise; line: LiveSet }) {
  const { units, records } = useLivePage();
  const isDesktop = useDesktop();
  const record = records.has(rowKey(exercise.key, line)) && <RecordMark />;
  const last = line.previous && doneText(line.previous, exercise, units);
  const seconds = line.logged?.rest_seconds_actual ?? 0;
  const rested = seconds > 0 && t('rested {time}', { time: formatClock(seconds) });
  const target = targetText(line, units) || '–';
  const title = last ? t('Last time {set}', { set: last }) : undefined;
  if (!isDesktop)
    return (
      <span className="set-goal">
        <span>{target}</span>
        <span className="truncate text-mu" title={title}>
          {record || rested || last}
        </span>
      </span>
    );
  return (
    <span className="set-goal">
      {/* One line: what no longer fits wraps out of sight whole, rather than being cut in half. */}
      <span className="flex h-[1lh] flex-wrap gap-x-2.5 overflow-hidden">
        <span className="max-w-full truncate">{target}</span>
        {record}
        {rested && <span className="text-mu">{rested}</span>}
      </span>
      <span className="truncate text-mu" title={title}>
        {last || '–'}
      </span>
    </span>
  );
}

/** The number of the set; on the phone it opens the options of the set. */
function Tag({
  isDesktop,
  current,
  ...menu
}: Omit<Parameters<typeof RowMenu>[0], 'className' | 'children'> & {
  isDesktop: boolean;
  current: boolean;
}) {
  const { exercise, line } = menu;
  const tag = setTag(line, exercise.lines);
  const className = cn('set-tag', isWarmup(line) && 'text-li', current && 'text-acd');
  if (isDesktop) return <span className={className}>{tag}</span>;
  return (
    <RowMenu {...menu} className={className}>
      {tag}
      <MoreVertical size={12} className="text-li" aria-hidden />
    </RowMenu>
  );
}

const Tick = (props: { logged: boolean; name: string; onToggle: () => void }) => (
  <button
    type="button"
    role="checkbox"
    aria-checked={props.logged}
    aria-label={
      props.logged
        ? t('Take back {name}', { name: props.name })
        : t('Log {name}', { name: props.name })
    }
    className="set-check"
    onClick={props.onToggle}
  >
    <Check size={16} strokeWidth={2.6} aria-hidden />
  </button>
);

interface SetRowProps {
  exercise: LiveExercise;
  line: LiveSet;
  /** The fields by column; null where the exercise has none, so the columns of all line up. */
  columns: readonly (Field | null)[];
  current: boolean;
  addable: LiveSet['type'] | null;
}

/** One set: what the plan asks for, last time, the fields to fill in and the tick that logs it. */
export function SetRow({ exercise, line, columns, current, addable }: SetRowProps) {
  const { units, typed, training } = useLivePage();
  const { toggle, onKeyDown } = useRowActions(exercise, line);
  const row = rowKey(exercise.key, line);
  const name = setName(line, exercise.lines);
  const isDesktop = useDesktop();
  const logged = line.logged !== null;
  const own: TypedSet = {
    ...(line.logged && shownValues(line.logged, line, exercise, units)),
    ...typed[row],
  };
  const hints = logged ? {} : hintsOf(exercise, line, units);
  // The tip of the set to do next names the percentage and its weight itself.
  const isSaid = current && !logged && line.tip?.reason === 'percent';
  const percent = isSaid ? null : setPercentText(exercise, line, units.weight);
  const details = [percent, detailText(line)].filter(Boolean).join(' · ');
  return (
    <li
      className="set-row"
      style={{ '--fields': columns.length } as CSSProperties}
      data-testid="set-row"
      data-logged={logged ? '' : undefined}
      aria-label={name}
      aria-current={current ? 'step' : undefined}
    >
      <Tag {...{ exercise, line, name, addable, current, isDesktop }} />
      <Goal exercise={exercise} line={line} />
      {columns.map((field, at) =>
        field === null || (field.id === 'effort' && !asksEffort(exercise, line, units)) ? (
          <span key={field?.id ?? at} />
        ) : (
          <SetField
            key={field.id}
            {...{ field, exercise, row, logged, onKeyDown }}
            label={`${line.type === 'hold' && field.id === 'count' ? t('Seconds') : field.head}, ${name}`}
            value={own[field.id] ?? ''}
            hint={hints[field.id] ?? ''}
            onType={(part) => training.type(exercise, line, part)}
            onLeave={() => training.commit(exercise, line)}
          />
        ),
      )}
      <Tick logged={logged} name={name} onToggle={() => toggle(false)} />
      {isDesktop && (
        <RowMenu {...{ exercise, line, name, addable }} className="set-menu">
          <MoreVertical size={15} />
        </RowMenu>
      )}
      {details && <span className="set-details">{details}</span>}
      <TipLine {...{ exercise, line, current }} />
    </li>
  );
}
