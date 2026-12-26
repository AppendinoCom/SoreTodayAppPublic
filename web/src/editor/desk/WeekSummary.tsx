import { TrendingDown } from 'lucide-react';
import { useState } from 'react';
import type { PlanWeekVolume } from '../../api/types';
import { muscleWord } from '../../catalog/shownWords';
import { formatNumber } from '../../lib/format';
import { TipRows, type TipText } from '../../ui/charts/ChartParts';
import { RowMark } from '../../ui/charts/RowMark';
import { cn } from '../../ui/cn';
import { NoticeLine } from '../../ui/NoticeLine';
import type { PlanUnit } from '../planUnit';
import { t } from '../../text/text';

const FIRST = 8;

/** "Hamstrings get 4 sets this week, usually 9." */
export function dropText(drop: PlanWeekVolume['drops'][number], unit: PlanUnit = 'Week'): string {
  const words = { muscle: muscleWord(drop.muscle), unit, usual: formatNumber(drop.usual) };
  if (drop.sets === 0)
    return t(
      '{muscle}: no sets this {unit, select, Cycle{cycle} other{week}}, {usual} in the {unit, select, Cycle{cycles} other{weeks}} before.',
      words,
    );
  return t(
    '{muscle}: {count, plural, one{{sets} set} other{{sets} sets}} this {unit, select, Cycle{cycle} other{week}}, {usual} in the {unit, select, Cycle{cycles} other{weeks}} before.',
    { ...words, count: drop.sets, sets: formatNumber(drop.sets) },
  );
}

/**
 * What the bar of a muscle says: its sets, and what it usually gets when that is much more.
 * Just "Sets", because the panel shows one routine too, not only a week.
 */
export function muscleTip(
  { muscle, sets }: PlanWeekVolume['muscles'][number],
  drops: PlanWeekVolume['drops'],
  unit: PlanUnit = 'Week',
): TipText {
  const usual = drops.find((drop) => drop.muscle === muscle)?.usual;
  const now = { name: t('Sets'), color: 'var(--ac)', value: formatNumber(sets) };
  const before = {
    name: t('In the {unit, select, Cycle{cycles} other{weeks}} before', { unit }),
    color: '',
    value: formatNumber(usual ?? 0),
  };
  return { title: muscleWord(muscle), rows: usual === undefined ? [now] : [now, before] };
}

function MuscleBar({ share, tip }: { share: number; tip: TipText }) {
  return (
    <RowMark tip={<TipRows {...tip} />} at={share} className="!block h-4 min-w-0">
      {(isRead) => (
        <span
          className={cn(
            'absolute inset-x-0 top-1/2 -translate-y-1/2 rounded-full bg-line',
            isRead ? 'h-2' : 'h-1',
          )}
          aria-hidden
        >
          <span className="block h-full rounded-full bg-ac" style={{ width: `${share * 100}%` }} />
        </span>
      )}
    </RowMark>
  );
}

/** Sets per muscle of the open week, from the draft as it is, and the muscles that fall behind. */
export function WeekSummary({
  week,
  title,
  isError,
  unit,
}: {
  week: PlanWeekVolume | undefined;
  title: string;
  isError: boolean;
  unit?: PlanUnit;
}) {
  const [all, setAll] = useState(false);
  const muscles = week?.muscles ?? [];
  const most = Math.max(1, ...muscles.map((muscle) => muscle.sets));
  return (
    <section aria-label={title}>
      <h3 className="desk-label">{title}</h3>
      {isError && !week && (
        <p className="text-[13px] text-mu">{t('The sets could not be counted.')}</p>
      )}
      {week && muscles.length === 0 && <p className="text-[13px] text-mu">{t('No sets yet.')}</p>}
      <ul>
        {muscles.slice(0, all ? undefined : FIRST).map((muscle) => (
          <li
            key={muscle.muscle}
            className="grid grid-cols-[92px_minmax(0,1fr)_30px] items-center gap-2 py-1 text-[13px]"
          >
            <span className="truncate" title={muscleWord(muscle.muscle)}>
              {muscleWord(muscle.muscle)}
            </span>
            <MuscleBar
              share={muscle.sets / most}
              tip={muscleTip(muscle, week?.drops ?? [], unit)}
            />
            <span className="text-right tabular-nums">{formatNumber(muscle.sets)}</span>
          </li>
        ))}
      </ul>
      {muscles.length > FIRST && (
        <button type="button" className="link mt-1 text-[13px]" onClick={() => setAll(!all)}>
          {all ? t('Show fewer') : t('{count} more', { count: muscles.length - FIRST })}
        </button>
      )}
      {week?.drops.map((drop) => (
        <NoticeLine key={drop.muscle} icon={TrendingDown} tone="warn" className="mt-2 text-[13px]">
          {dropText(drop, unit)}
        </NoticeLine>
      ))}
    </section>
  );
}
