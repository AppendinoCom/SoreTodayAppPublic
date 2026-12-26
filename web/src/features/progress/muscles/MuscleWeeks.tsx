import { muscleWord } from '../../../catalog/shownWords';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { MusclesOverTime } from '../../../api/types';
import { bucketPoints, musclePath, useOpens } from '../../../stats/opens';
import { openEnd, stretchOf } from '../../../stats/period';
import { usePeriod } from '../../../stats/useStats';
import { BarChart } from '../../../ui/charts/BarChart';
import { Section } from '../../../ui/Section';
import { useDesktop } from '../../../ui/useDesktop';
import { t } from '../../../text/text';
import { countOfPartSets, countOfSets } from '../../../text/counts';

/** Charts on a phone until the rest is asked for; one under another they make a long page. */
const SHOWN_ON_PHONE = 6;

const TITLE = {
  day: t('Day by day'),
  week: t('Week by week'),
  month: t('Month by month'),
} as const;

/** Each muscle's own series, all on one scale so that they can be read against each other. */
export function MuscleWeeks({ data }: { data: MusclesOverTime }) {
  const { link } = usePeriod();
  const opens = useOpens();
  const desktop = useDesktop();
  const [showsAll, setShowsAll] = useState(false);
  const { buckets, period } = data;
  const by = stretchOf(buckets);
  const trained = data.muscles.filter((entry) => entry.now.sets > 0);
  const top = Math.max(...trained.flatMap((entry) => entry.series), 0);
  if (trained.length === 0) return null;
  const isCut = !desktop && !showsAll && trained.length > SHOWN_ON_PHONE;
  return (
    <Section title={TITLE[by]} meta={t('Sets, all on one scale')}>
      <div className="grid gap-x-8 gap-y-6 pt-4 sm:grid-cols-2 wide:grid-cols-3">
        {(isCut ? trained.slice(0, SHOWN_ON_PHONE) : trained).map((entry) => (
          <div key={entry.muscle} className="min-w-0">
            <p className="mb-1 flex items-baseline justify-between gap-2 text-[13px]">
              <Link
                to={link(musclePath(entry.muscle))}
                className="truncate font-medium hover:underline"
              >
                {muscleWord(entry.muscle)}
              </Link>
              <span className="shrink-0 tabular-nums text-mu">
                {countOfSets(Math.round(entry.now.sets))}
              </span>
            </p>
            <BarChart
              label={t('{muscle}, sets', { muscle: muscleWord(entry.muscle) })}
              points={bucketPoints(
                buckets,
                openEnd(period),
                (_, index) => [entry.series[index] ?? 0],
                (bucket, _, index) =>
                  (entry.series[index] ?? 0) > 0
                    ? opens.muscleIn(entry.muscle, bucket.from, by)
                    : undefined,
              )}
              series={[{ name: t('Sets'), color: 'var(--ac)' }]}
              format={(value) => countOfPartSets(value)}
              top={top}
              height={104}
            />
          </div>
        ))}
      </div>
      {isCut && (
        <button type="button" className="link mt-3 text-[13px]" onClick={() => setShowsAll(true)}>
          {t('Show all {rowsCount}', { rowsCount: trained.length })}
        </button>
      )}
    </Section>
  );
}
