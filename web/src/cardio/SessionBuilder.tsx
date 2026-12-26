import { ArrowDown, ArrowUp, Plus, Trash2 } from 'lucide-react';
import { formatClock, formatNumber } from '../lib/format';
import { usePreferences } from '../prefs/PreferencesProvider';
import { ErrorState, Spinner } from '../ui/States';
import { cn } from '../ui/cn';
import { useRowDrag } from '../ui/useRowDrag';
import { fromMeters } from './amounts';
import type { BuilderContext } from './BlockFields';
import { BlockRow } from './BlockRow';
import { patchBlock, withoutBlock } from './blocks';
import { blockTitle, NEW_BLOCK_LABEL, TEMPLATE_LABEL } from './labels';
import { SessionShape } from './SessionShape';
import type { CardioCatalogue, CardioTemplate, NewBlock } from './types';
import { useCardioCatalogue, type SessionDraft } from './useCardio';
import { useZoneBounds } from './useZoneBounds';
import { t, tc } from '../text/text';

const NEW_BLOCKS: readonly NewBlock[] = ['warmup', 'steady', 'intervals', 'cooldown'];
const USUAL_MINUTES = 30;
const LENGTHS = [10, 15, 20, 25, 30, 35, 40, 45, 50, 60, 75, 90, 120];

/** The template a session starts from and over how many minutes; picking either lays it out anew. */
function StartFrom({ draft, catalogue }: { draft: SessionDraft; catalogue: CardioCatalogue }) {
  const minutes = Math.round((draft.session?.seconds || USUAL_MINUTES * 60) / 60);
  const template = draft.session?.template ?? draft.request.template ?? 'custom';
  const hasLength = catalogue.templates.find(({ id }) => id === template)?.minutes != null;
  const lengths = [...new Set([...LENGTHS, minutes])].sort((a, b) => a - b);
  return (
    <div className={cn('grid gap-3', hasLength && 'grid-cols-[minmax(0,1fr)_110px]')}>
      <label className="block">
        <span className="label">{t('Start from')}</span>
        <select
          className="field"
          value={template}
          onChange={(event) => draft.fill(event.target.value as CardioTemplate, USUAL_MINUTES)}
        >
          {catalogue.templates.map(({ id }) => (
            <option key={id} value={id}>
              {TEMPLATE_LABEL[id]}
            </option>
          ))}
        </select>
      </label>
      {hasLength && (
        <label className="block">
          <span className="label">{tc('time', 'Length')}</span>
          <select
            className="field"
            value={minutes}
            onChange={(event) => draft.fill(template, Number(event.target.value))}
          >
            {lengths.map((length) => (
              <option key={length} value={length}>
                {t('{minutes} min', { minutes: length })}
              </option>
            ))}
          </select>
        </label>
      )}
    </div>
  );
}

function AddBlock({ draft }: { draft: SessionDraft }) {
  return (
    <div className="flex flex-wrap items-center gap-x-1 gap-y-1 pt-2">
      <span className="mr-1 text-[13px] text-mu">{t('Add block')}</span>
      {NEW_BLOCKS.map((kind) => (
        <button
          key={kind}
          type="button"
          className="btn btn-ghost btn-sm text-tx"
          disabled={!draft.settled}
          onClick={() => draft.add(kind)}
        >
          <Plus size={13} /> {NEW_BLOCK_LABEL[kind]}
        </button>
      ))}
    </div>
  );
}

function BlockList({ draft, context }: { draft: SessionDraft; context: BuilderContext }) {
  const { blocks, session } = draft;
  // The API says where a block may end up.
  const drag = useRowDrag(draft.move);
  if (blocks.length === 0)
    return <p className="py-3 text-[13px] text-mu">{t('Add a block to build the session.')}</p>;
  return (
    <ul>
      {blocks.map((block, index) => (
        <li
          key={index}
          aria-label={blockTitle(block)}
          className={cn('border-b border-line', drag.over === index && 'bg-hover')}
          {...drag.row(index)}
        >
          <BlockRow
            block={block}
            index={index}
            session={session}
            context={context}
            grip={drag.grip(index)}
            onChange={(next) => draft.change(patchBlock(blocks, index, next))}
            menu={[
              {
                label: t('Move up'),
                icon: <ArrowUp size={14} />,
                disabled: index === 0 || !draft.settled,
                onSelect: () => draft.move(index, index - 1),
              },
              {
                label: t('Move down'),
                icon: <ArrowDown size={14} />,
                disabled: index === blocks.length - 1 || !draft.settled,
                onSelect: () => draft.move(index, index + 1),
              },
              {
                label: t('Remove block'),
                icon: <Trash2 size={14} />,
                danger: true,
                ruled: true,
                onSelect: () => draft.change(withoutBlock(blocks, index)),
              },
            ]}
          />
        </li>
      ))}
    </ul>
  );
}

/** A cardio session built from blocks: where it starts from, its shape and its blocks. */
export function SessionBuilder({
  draft,
  allowDistance = true,
}: {
  draft: SessionDraft;
  allowDistance?: boolean;
}) {
  const { prefs } = usePreferences();
  const catalogue = useCardioCatalogue();
  const bounds = useZoneBounds();
  if (catalogue.isError)
    return <ErrorState error={catalogue.error} onRetry={() => void catalogue.refetch()} />;
  if (catalogue.isPending || (!draft.session && !draft.error)) return <Spinner />;
  const { session } = draft;
  const context: BuilderContext = {
    limits: catalogue.data.builder,
    unit: prefs.distanceUnit,
    bounds,
    allowDistance,
  };
  const total = [
    session && session.seconds > 0 && formatClock(session.seconds),
    session?.meters != null &&
      `${formatNumber(fromMeters(session.meters, prefs.distanceUnit), 2)} ${prefs.distanceUnit}`,
  ].filter(Boolean);
  return (
    <div className="session-builder" data-settled={draft.settled}>
      <StartFrom draft={draft} catalogue={catalogue.data} />
      {session && <SessionShape parts={session.parts} className="mt-4" />}
      <div className="mt-4 flex items-baseline justify-between border-b border-line pb-1.5">
        <h3 className="text-[13px] font-semibold">{t('Blocks')}</h3>
        {total.length > 0 && (
          <span className="text-[13px] text-mu tabular-nums">
            {t('Total {amount}', { amount: total.join(' · ') })}
          </span>
        )}
      </div>
      <BlockList draft={draft} context={context} />
      <AddBlock draft={draft} />
      {draft.error ? (
        <p className="mt-2 text-[13px] text-rd">{t('Could not work it out.')}</p>
      ) : null}
    </div>
  );
}
