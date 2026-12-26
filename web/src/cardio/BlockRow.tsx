import { GripVertical } from 'lucide-react';
import type { HTMLAttributes, ReactNode } from 'react';
import { formatClock } from '../lib/format';
import { Menu, type MenuItem } from '../ui/Menu';
import { AmountCell, DistanceCell, TimeCell, ZoneCell, type BuilderContext } from './BlockFields';
import { isByDistance, measuredBy, readPart, withPart, withRounds } from './blocks';
import { PART_LABEL, partKindOf } from './labels';
import { toMeters } from './amounts';
import type { CardioBlock, CardioPart, CardioSession, IntervalBlock, StepBlock } from './types';
import { inSentence, t } from '../text/text';

/** One line of a block: what it is, how long, how hard. */
function Line({
  name,
  amount,
  target,
  aside,
  lead,
}: {
  name: ReactNode;
  amount: ReactNode;
  target?: ReactNode;
  aside?: ReactNode;
  lead?: ReactNode;
}) {
  return (
    <div className="session-line">
      <span className="flex items-center text-li">{lead}</span>
      <span className="min-w-0 truncate">{name}</span>
      <span className="session-fields">
        <span className="flex min-w-0 items-center gap-1">{amount}</span>
        <span className="flex-1">{target}</span>
      </span>
      <span className="session-aside">{aside}</span>
    </div>
  );
}

function StepAmount({
  block,
  context,
  onChange,
}: {
  block: StepBlock;
  context: BuilderContext;
  onChange: (block: CardioBlock) => void;
}) {
  const { part } = block;
  const kind = partKindOf(block);
  const byDistance = isByDistance(part);
  const set = (next: CardioPart) => onChange(withPart(block, next));
  return (
    <>
      {byDistance ? (
        <DistanceCell
          meters={part.meters!}
          unit={context.unit}
          range={context.limits.distance}
          onChange={(meters) => set({ ...part, meters })}
        />
      ) : (
        <TimeCell
          seconds={part.seconds ?? 600}
          kind={kind}
          range={context.limits.seconds}
          onChange={(seconds) => set({ ...part, seconds })}
        />
      )}
      {kind === 'steady' && (context.allowDistance || byDistance) && (
        <select
          className="cell-field cell-select"
          aria-label={t('Set the steady part by')}
          value={byDistance ? 'distance' : 'time'}
          onChange={(event) =>
            set(
              measuredBy(
                part,
                event.target.value as 'time' | 'distance',
                toMeters(1, context.unit),
              ),
            )
          }
        >
          <option value="time">{t('Time')}</option>
          <option value="distance">{t('Distance')}</option>
        </select>
      )}
    </>
  );
}

/** The work, the rest and the rounds of an interval set, a line each. */
function IntervalLines({
  block,
  index,
  session,
  context,
  onChange,
}: {
  block: IntervalBlock;
  index: number;
  session: CardioSession | undefined;
  context: BuilderContext;
  onChange: (block: CardioBlock) => void;
}) {
  const line = (key: 'work' | 'rest', kind: 'work' | 'recovery') => {
    const part = block[key];
    return (
      <Line
        name={<span className="pl-3 text-mu">{PART_LABEL[kind]}</span>}
        amount={
          <TimeCell
            seconds={part.seconds ?? 30}
            kind={kind}
            range={context.limits.seconds}
            onChange={(seconds) => onChange({ ...block, [key]: { seconds, cardio: part.cardio } })}
          />
        }
        target={
          <ZoneCell
            part={part}
            kind={kind}
            read={readPart(session, index, kind)}
            context={context}
            onChange={(next) => onChange({ ...block, [key]: next })}
          />
        }
      />
    );
  };
  return (
    <>
      {line('work', 'work')}
      {line('rest', 'recovery')}
      <label className="flex cursor-pointer items-center gap-2 pb-1.5 pl-[34px] text-[13px] text-mu">
        <input
          type="checkbox"
          className="accent-[var(--ac)]"
          checked={block.rest_after_last}
          onChange={(event) => onChange({ ...block, rest_after_last: event.target.checked })}
        />
        {t('Rest after last round')}
      </label>
    </>
  );
}

function Rounds({
  block,
  context,
  onChange,
}: {
  block: IntervalBlock;
  context: BuilderContext;
  onChange: (block: CardioBlock) => void;
}) {
  const range = context.limits.rounds;
  const set = (rounds: number) => onChange(withRounds(block, rounds, range));
  return (
    <>
      <AmountCell
        value={String(block.rounds)}
        label={t('Rounds')}
        less={t('Fewer rounds')}
        more={t('More rounds')}
        isValid={(text) => /^\d{1,2}$/.test(text.trim()) && Number(text) >= range.min}
        onCommit={(text) => set(Number(text))}
        onLess={() => set(block.rounds - 1)}
        onMore={() => set(block.rounds + 1)}
        disabled={{ less: block.rounds <= range.min, more: block.rounds >= range.max }}
      />
      <span className="text-[13px] text-mu">
        {t('{rounds, plural, one{rounds} other{rounds}}', { rounds: block.rounds })}
      </span>
    </>
  );
}

interface BlockRowProps {
  block: CardioBlock;
  index: number;
  session: CardioSession | undefined;
  context: BuilderContext;
  menu: readonly MenuItem[];
  /** What makes the handle drag its block. */
  grip: HTMLAttributes<HTMLElement>;
  onChange: (block: CardioBlock) => void;
}

/** A block of the session, every part of it changed where it stands. */
export function BlockRow(props: BlockRowProps) {
  const { block, index, session, context, menu, grip, onChange } = props;
  const isStep = block.type === 'step';
  const name = isStep ? (PART_LABEL[partKindOf(block)] ?? PART_LABEL.steady) : t('Interval set');
  const total = session?.blocks[index]?.total_seconds;
  const amount = isStep ? (
    <StepAmount block={block} context={context} onChange={onChange} />
  ) : (
    <Rounds block={block} context={context} onChange={onChange} />
  );
  return (
    <>
      <Line
        lead={
          <span {...grip} title={t('Drag to reorder')} className="cursor-grab max-lg:hidden">
            <GripVertical size={14} aria-hidden />
          </span>
        }
        name={<span className="font-medium">{name}</span>}
        amount={amount}
        target={
          isStep && (
            <ZoneCell
              part={block.part}
              kind={partKindOf(block)}
              read={readPart(session, index)}
              context={context}
              onChange={(part) => onChange(withPart(block, part))}
            />
          )
        }
        aside={
          <>
            {total !== undefined && <span className="text-[13px]">{formatClock(total)}</span>}
            <Menu
              label={t('Actions of {block} {number}', {
                block: inSentence(name),
                number: index + 1,
              })}
              items={menu}
            />
          </>
        }
      />
      {!isStep && <IntervalLines {...{ block, index, session, context, onChange }} />}
    </>
  );
}
