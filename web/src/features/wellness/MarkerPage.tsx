import { ArrowLeft } from 'lucide-react';
import { Link, Navigate, useParams } from 'react-router-dom';
import type { WellnessDay } from '../../api/types';
import { formatDay, todayString } from '../../lib/format';
import { Figures, type Figure } from '../../stats/Figures';
import { clockTicks, type Ticks } from '../../ui/charts/scale';
import { Section } from '../../ui/Section';
import { ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { FromDayLine } from '../../wellness/DayLines';
import {
  isMarker,
  MARKER_ABOUT,
  markerAmount,
  markerNumber,
  markerRange,
  markersOf,
  markerStanding,
  markerSubtitle,
  markerTitle,
  markerUnit,
  type Marker,
  type MarkerValue,
} from '../../wellness/markers';
import { latestSent } from '../../wellness/snapshot';
import { averageName } from '../../wellness/trendPoints';
import { trendOf, type DayValue, type spanOf, type Trend } from '../../wellness/trends';
import { useRecentWellness } from '../../wellness/useWellness';
import { TrendLine } from './trends/TrendLine';
import { useSpan } from './useSpan';
import { t } from '../../text/text';

type Span = ReturnType<typeof spanOf>;

/** Days asked for at least, so that a week still finds the newest value. */
const LEAST_DAYS = 30;

/** The newest value of a marker with the day it was measured on. */
function newestOf(days: readonly WellnessDay[], marker: Marker) {
  for (const day of days) {
    const value = markersOf(day)[marker];
    if (value) return { value, day: value.day ?? day.day };
  }
  return null;
}

/**
 * The values measured on their own day, of the kind the newest is of: RMSSD and SDNN, or a
 * temperature and its deviation, never share a line.
 */
export function seriesOf(
  days: readonly WellnessDay[],
  marker: Marker,
  kind: string | null | undefined,
): DayValue[] {
  return days.flatMap((day) => {
    const value = markersOf(day)[marker];
    if (!value || value.day || (value.kind ?? null) !== (kind ?? null)) return [];
    return [{ day: day.day, value: value.value }];
  });
}

function figuresOf(
  marker: Marker,
  newest: { value: MarkerValue; day: string },
  trend: Trend,
  span: Span,
) {
  const { value, day } = newest;
  const amount = (of: number) => markerAmount(marker, of, value.kind);
  const items: Figure[] = [
    { key: 'latest', label: t('Latest'), value: amount(value.value), detail: formatDay(day) },
  ];
  if (!trend.stats) return items;
  const { average, lowest, highest, days } = trend.stats;
  return [
    ...items,
    { key: 'average', label: averageName(span.value), value: amount(average) },
    { key: 'lowest', label: t('Lowest'), value: amount(lowest) },
    { key: 'highest', label: t('Highest'), value: amount(highest) },
    {
      key: 'days',
      label: t('Days with a value'),
      value: days,
      detail: t('of {days}', { days: span.days }),
    },
  ];
}

/** Whole and half hours under minutes of sleep. */
function hourTicks({ marks }: Trend): Ticks | undefined {
  if (marks.length === 0) return undefined;
  const { low, high, values } = clockTicks(marks.map(({ value }) => value * 60));
  return { low: low / 60, high: high / 60, values: values.map((seconds) => seconds / 60) };
}

/** Where the newest value stands against the lifter's own normal range. */
function standingText(marker: Marker, value: MarkerValue): string | null {
  const range = markerRange(marker, value);
  if (marker === 'timeAsleep') return markerStanding(marker, value);
  if (range === null) {
    return value.nights == null
      ? null
      : t('A normal range needs 7 days with a value; {nights} so far.', { nights: value.nights });
  }
  const unit = markerUnit(marker);
  return `${markerStanding(marker, value)}, ${range}${unit && ` ${unit}`}`;
}

function MarkerBody({
  marker,
  days,
  span,
  today,
}: {
  marker: Marker;
  days: readonly WellnessDay[];
  span: Span;
  today: string;
}) {
  const newest = newestOf(days, marker);
  if (!newest)
    return (
      <p className="text-sm text-mu">
        {span.value === '182'
          ? t('No values in the last 6 months.')
          : t(
              '{count, plural, one{No values in the last {count} day.} other{No values in the last {count} days.}}',
              { count: span.days },
            )}
      </p>
    );
  const { value } = newest;
  const trend = trendOf(seriesOf(days, marker, value.kind), today, span.days);
  const isRanged = marker !== 'timeAsleep' && value.low != null && value.high != null;
  return (
    <div className="space-y-5 lg:space-y-7">
      <Figures items={figuresOf(marker, newest, trend, span)} />
      <Section title={t('Over time')} meta={standingText(marker, value)}>
        <div className="pt-3">
          <TrendLine
            trend={trend}
            days={span.days}
            name={markerTitle(marker, value)}
            none={t('No values in this range')}
            ticks={marker === 'timeAsleep' ? hourTicks(trend) : undefined}
            color="var(--ac)"
            format={(of) => markerAmount(marker, of, value.kind)}
            tickFormat={(of) => markerNumber(marker, of, value.kind)}
            band={isRanged ? { low: value.low ?? 0, high: value.high ?? 0 } : undefined}
            height={260}
          />
        </div>
      </Section>
      <p className="max-w-prose text-sm text-mu">{MARKER_ABOUT[marker]}</p>
    </div>
  );
}

function MarkerView({ marker }: { marker: Marker }) {
  const { span, picker } = useSpan();
  const today = todayString();
  const query = useRecentWellness(Math.max(span.days, LEAST_DAYS), { details: 'markers' });
  const days = query.data?.days ?? [];
  const newest = newestOf(days, marker);
  const sent = latestSent(days)?.day;
  return (
    <>
      <PageHeader
        title={markerTitle(marker, newest?.value)}
        desktopMeta={markerSubtitle(marker, newest?.value)}
        back={
          <Link to="/wellness" className="link inline-flex items-center gap-1 text-sm">
            <ArrowLeft size={14} /> {t('Wellness')}
          </Link>
        }
      />
      {query.isPending ? (
        <PageLoader label={t('Loading the values…')} />
      ) : query.isError ? (
        <ErrorState error={query.error} onRetry={() => void query.refetch()} />
      ) : (
        <div className="space-y-5 lg:space-y-7">
          {picker}
          {sent && <FromDayLine shown={sent} today={today} />}
          <MarkerBody marker={marker} days={days} span={span} today={today} />
        </div>
      )}
    </>
  );
}

/** One biomarker over up to half a year, with its normal range. */
export function MarkerPage() {
  const { marker = '' } = useParams();
  return isMarker(marker) ? <MarkerView marker={marker} /> : <Navigate to="/wellness" replace />;
}
