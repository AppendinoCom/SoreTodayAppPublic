import { muscleWord } from '../../../catalog/shownWords';
import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import type { MuscleRow, MusclesOverTime } from '../../../api/types';
import { FigureLegend, MuscleFigure } from '../../../figure/MuscleFigure';
import { useViews } from '../../../figure/useViews';
import type { FigureView } from '../../../figure/viewParts';
import { viewTip } from '../../../figure/views';
import { formatNumber } from '../../../lib/format';
import { Change } from '../../../stats/Figures';
import { musclePath, useOpens } from '../../../stats/opens';
import { isComparable } from '../../../stats/period';
import { usePeriod } from '../../../stats/useStats';
import { amountChange } from '../../../stats/words';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { RangeBar } from '../../../ui/charts/Small';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import { t } from '../../../text/text';

const TOP_MUSCLES = 8;

/** The body by its sets, and the muscles that got most of them beside it. */
export function MusclesSection({ data }: { data: MusclesOverTime }) {
  const { link } = usePeriod();
  const opens = useOpens();
  const [view] = useViews(data);
  const [pointed, setPointed] = useState<string | null>(null);
  const trained = useMemo(
    () =>
      data.muscles
        .filter((entry) => entry.now.sets > 0)
        .sort((a, b) => b.now.sets_per_week - a.now.sets_per_week),
    [data.muscles],
  );
  const top = Math.max(20, ...trained.map((entry) => entry.now.sets_per_week));
  return (
    <Section
      title={t('Muscles')}
      meta={t('Sets a week, shaded: your range')}
      actions={
        <Link to={link('/progress/muscles')} className="link text-[13px]">
          {t('All muscles')}
        </Link>
      }
    >
      {trained.length === 0 && <ChartEmpty>{t('No sets in this period.')}</ChartEmpty>}
      {trained.length > 0 && view && (
        <div className="grid gap-x-8 gap-y-4 pt-4 sm:grid-cols-[220px_minmax(0,1fr)]">
          <div>
            <MuscleFigure
              muscles={data.muscles}
              view={view}
              opensOf={opens.muscle}
              marked={pointed}
              onRead={setPointed}
              className="mx-auto max-w-[220px]"
            />
            <FigureLegend view={view} muscles={data.muscles} className="mt-2" />
          </div>
          <ul>
            {trained.slice(0, TOP_MUSCLES).map((entry) => (
              <MuscleLine
                key={entry.muscle}
                entry={entry}
                view={view}
                top={top}
                compares={isComparable(data.period)}
                isPointed={entry.muscle === pointed}
                onPoint={setPointed}
              />
            ))}
          </ul>
        </div>
      )}
    </Section>
  );
}

function MuscleLine({
  entry,
  view,
  top,
  compares,
  isPointed,
  onPoint,
}: {
  entry: MuscleRow;
  view: FigureView;
  top: number;
  compares: boolean;
  isPointed: boolean;
  onPoint: (muscle: string | null) => void;
}) {
  const { link } = usePeriod();
  const { muscle, now, before, range } = entry;
  return (
    <li
      className={cn('border-b border-line', isPointed && 'bg-hover')}
      onPointerEnter={() => onPoint(muscle)}
      onPointerLeave={() => onPoint(null)}
      onFocus={() => onPoint(muscle)}
      onBlur={() => onPoint(null)}
    >
      <Link
        to={link(musclePath(muscle))}
        className="grid grid-cols-[6.5rem_minmax(0,1fr)_2.5rem_5.5rem] items-center gap-3 py-2 text-sm hover:bg-hover"
      >
        <span className="truncate">{muscleWord(muscle)}</span>
        <RangeBar
          value={now.sets_per_week}
          before={compares ? before?.sets_per_week : null}
          range={range ? [range[0] ?? 0, range[1] ?? 0] : undefined}
          top={top}
          tip={viewTip(view, entry, { text: t('Opens the muscle') })}
        />
        <span className="text-right font-medium tabular-nums">
          {formatNumber(now.sets_per_week)}
        </span>
        <span className="text-right text-xs">
          <Change>
            {compares && before
              ? amountChange(now.sets_per_week - before.sets_per_week)
              : t('{times}× a week', { times: formatNumber(now.days_per_week) })}
          </Change>
        </span>
      </Link>
    </li>
  );
}
