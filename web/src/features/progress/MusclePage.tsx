import { muscleWord } from '../../catalog/shownWords';
import { ArrowLeft } from 'lucide-react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import type { MuscleOverTime } from '../../api/types';
import { rangeText } from '../../figure/viewParts';
import { formatNumber } from '../../lib/format';
import { Figures, type Figure } from '../../stats/Figures';
import { bucketPoints, musclePath, useOpens } from '../../stats/opens';
import { isComparable, openEnd, stretchOf } from '../../stats/period';
import { usePeriod, useStats } from '../../stats/useStats';
import { amountChange, daysAgo, REGION_NAMES } from '../../stats/words';
import { BarChart } from '../../ui/charts/BarChart';
import { ChartEmpty } from '../../ui/charts/ChartParts';
import { PageColumns } from '../../ui/PageColumns';
import { Section } from '../../ui/Section';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { MuscleStatsBar, useMusclePeriod } from './muscles/MusclePeriods';
import { MuscleExercises, MuscleLifts, MuscleWorkouts } from './muscles/MuscleSources';
import { MuscleStands } from './muscles/MuscleStands';
import { pickedBucket, type PickedBucket } from './muscles/pickedBucket';
import { inSentence, t } from '../../text/text';
import { countOfSets } from '../../text/counts';

/** One muscle: its sets over time and where they came from. */
export function MusclePage() {
  const { muscle = '' } = useParams();
  const { link } = usePeriod();
  const period = useMusclePeriod();
  const query = useStats<MuscleOverTime>(
    `/v1/stats/muscles/${encodeURIComponent(muscle)}`,
    period.query,
  );
  const region = query.data ? REGION_NAMES[query.data.region] : '';
  return (
    <>
      <PageHeader
        title={muscleWord(muscle)}
        desktopMeta={query.data?.region === muscle.toLowerCase() ? '' : region}
        back={
          <Link
            to={link('/progress/muscles')}
            className="link inline-flex items-center gap-1 text-sm"
          >
            <ArrowLeft size={14} /> {t('Muscles')}
          </Link>
        }
      />
      <MuscleStatsBar dates={query.data?.period} isLoading={query.isPlaceholderData} />
      {query.isPending ? (
        <PageLoader label={t('Loading the muscle…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <Muscle data={query.data} />
      )}
    </>
  );
}

function figuresOf(data: MuscleOverTime): Figure[] {
  const { now, before, period } = data;
  const compares = isComparable(period);
  const against = (value: number, was: number | undefined) => {
    if (was === undefined) return undefined;
    return compares
      ? t('{change} · before {before}', {
          change: amountChange(value - was),
          before: formatNumber(was),
        })
      : t('before {before}', { before: formatNumber(was) });
  };
  return [
    {
      key: 'sets',
      label: t('Sets a week'),
      value: formatNumber(now.sets_per_week),
      detail: against(now.sets_per_week, before?.sets_per_week),
    },
    {
      key: 'days',
      label: t('Times a week'),
      value: formatNumber(now.days_per_week),
      detail: against(now.days_per_week, before?.days_per_week),
    },
    {
      key: 'share',
      label: t('Share of all sets'),
      value: `${Math.round(now.share * 100)}%`,
      detail: before
        ? t('before {before}', { before: `${Math.round(before.share * 100)}%` })
        : undefined,
    },
    { key: 'last', label: t('Last trained'), value: daysAgo(data.days_since) },
  ];
}

function Muscle({ data }: { data: MuscleOverTime }) {
  const [params] = useSearchParams();
  const picked = pickedBucket(data.buckets, params.get('in'));
  return (
    <PageColumns
      main={
        <>
          <Figures items={figuresOf(data)} />
          <SetsOverTime data={data} picked={picked} />
          <MuscleExercises data={data} picked={picked} />
        </>
      }
      aside={
        <>
          <MuscleStands data={data} />
          <MuscleLifts data={data} />
          <MuscleWorkouts data={data} picked={picked} />
        </>
      }
    />
  );
}

/** Where a stretch of the muscle leads: to itself alone, or back to the whole period. */
function useStretchOpens({ buckets, series, muscle }: MuscleOverTime, picked: PickedBucket | null) {
  const { link } = usePeriod();
  const opens = useOpens();
  const by = stretchOf(buckets);
  return (from: string, index: number) => {
    if ((series[index] ?? 0) <= 0) return undefined;
    return picked?.index === index
      ? { to: link(musclePath(muscle)), text: t('Shows the whole period again') }
      : {
          ...opens.muscleIn(muscle, from, by),
          text: t(
            '{by, select, day{Shows this day only} month{Shows this month only} other{Shows this week only}}',
            { by },
          ),
        };
  };
}

/** The range the sets of a week are meant to be in. */
function goalBand(range: MuscleOverTime['range']) {
  if (!range) return undefined;
  const [low = 0, high = 0] = range;
  const name = t('{range}, the range of your goal and level', { range: rangeText(range) });
  return { low, high, name };
}

/** Its sets per week or month; the range shows on weeks, which it is about. */
function SetsOverTime({ data, picked }: { data: MuscleOverTime; picked: PickedBucket | null }) {
  const { buckets, series, range, period, muscle } = data;
  const { link } = usePeriod();
  const by = stretchOf(buckets);
  const opensOf = useStretchOpens(data, picked);
  return (
    <Section
      title={t('{by, select, day{Sets a day} month{Sets a month} other{Sets a week}}', { by })}
      actions={
        picked && (
          <span className="text-[13px]">
            <span className="text-mu">{picked.title}</span>
            <Link to={link(musclePath(muscle))} className="link ml-3">
              {t('Show the whole period')}
            </Link>
          </span>
        )
      }
    >
      {data.now.sets === 0 ? (
        <ChartEmpty>{t('Nothing trained this muscle in this period.')}</ChartEmpty>
      ) : (
        <div className="pt-3">
          <BarChart
            label={t(
              '{by, select, day{Sets of {muscle} per day} month{Sets of {muscle} per month} other{Sets of {muscle} per week}}',
              {
                muscle: inSentence(muscleWord(muscle)),
                by,
              },
            )}
            points={bucketPoints(
              buckets,
              openEnd(period),
              (_, index) => [series[index] ?? 0],
              (bucket, _, index) => opensOf(bucket.from, index),
            )}
            series={[{ name: t('Sets'), color: 'var(--ac)' }]}
            format={(value) => countOfSets(Math.round(value))}
            band={by === 'week' ? goalBand(range) : undefined}
            picked={picked?.from}
            height={220}
          />
        </div>
      )}
    </Section>
  );
}
