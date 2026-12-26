import type { WellnessDay } from '../../../api/types';
import { formatNumber } from '../../../lib/format';
import { BarChart } from '../../../ui/charts/BarChart';
import type { Band } from '../../../ui/charts/Plot';
import { Section } from '../../../ui/Section';
import { knowsStrain, NOT_WORKED_OUT, scoreGap, strainGap } from '../../../wellness/trendGaps';
import {
  averageName,
  barPoints,
  normalText,
  normalThatDay,
  valuesOf,
} from '../../../wellness/trendPoints';
import { isWeekly, trendOf, type spanOf } from '../../../wellness/trends';
import { TrendLine, TrendSection } from './TrendLine';
import { t } from '../../../text/text';

export interface TrendProps {
  days: readonly WellnessDay[];
  today: string;
  span: ReturnType<typeof spanOf>;
}

type Score = 'readiness' | 'sleep';

/** The range as it stands now, the newest day counted in. */
function normalNow(days: readonly WellnessDay[], score: Score) {
  const newest = days.find((day) => day.scores?.normals)?.scores?.normals;
  return newest?.after?.[score] ?? newest?.[score] ?? null;
}

function bandOf(range: ReturnType<typeof normalNow>): Band | undefined {
  const { low, high } = range ?? {};
  return low == null || high == null ? undefined : { low, high };
}

const whole = (value: number) => String(Math.round(value));

/** Readiness or the Sleep score over the range, against what is normal for the lifter. */
export function ScoreTrend({
  days,
  today,
  span,
  score,
  title,
  color,
}: TrendProps & { score: Score; title: string; color: string }) {
  const trend = trendOf(
    valuesOf(days, ({ scores }) => scores?.[score]),
    today,
    span.days,
  );
  const normalsOf = new Map(days.map((day) => [day.day, day.scores?.normals]));
  const normal = normalNow(days, score);
  return (
    <TrendSection
      title={title}
      meta={normalText(normal)}
      number={trend.stats && whole(trend.stats.average)}
      numberNote={averageName(span.value)}
      trend={trend}
      days={span.days}
      name={title}
      color={color}
      format={whole}
      band={bandOf(normal)}
      minSpan={20}
      none={scoreGap(days, trend.from, score)}
      noteOf={(day) => normalThatDay(normalsOf.get(day)?.[score])}
    />
  );
}

/** Strain of the days with training; a week shows the mean of its active days. */
export function StrainTrend({ days, today, span }: TrendProps) {
  const active = valuesOf(days, ({ scores }) => scores?.strain?.value).filter(
    ({ value }) => value > 0,
  );
  const trend = trendOf(active, today, span.days);
  const count = trend.stats?.days ?? 0;
  const weekly = isWeekly(span.days);
  if (!knowsStrain(days, trend.from))
    return (
      <Section title={t('Strain')}>
        <p className="py-2.5 text-sm text-mu">{NOT_WORKED_OUT}</p>
      </Section>
    );
  return (
    <Section
      title={t('Strain')}
      meta={
        count === 0
          ? t('No training')
          : t('{count, plural, one{{count} active day} other{{count} active days}}', { count })
      }
    >
      {count > 0 && (
        <div className="pt-3">
          <BarChart
            label={
              weekly ? t('Average Strain of the active days of each week') : t('Strain of each day')
            }
            points={barPoints(trend, today, span.days, strainGap(days, weekly))}
            series={[{ name: t('Strain'), color: 'var(--ex)' }]}
            format={whole}
            height={150}
          />
        </div>
      )}
    </Section>
  );
}

const ANSWERS = [
  { key: 'soreness', name: t('Soreness'), color: 'var(--am)' },
  { key: 'rested', name: t('Rested'), color: 'var(--ac)' },
  { key: 'stress', name: t('Stress'), color: 'var(--ex)' },
] as const;

const SCALE = { low: 1, high: 5, values: [1, 3, 5] };

const oneDecimal = (value: number) => formatNumber(value, 1);

/** Each answer of the check-in over the range with its average. */
export function CheckInTrends({ days, today, span }: TrendProps) {
  return (
    <Section title={t('Check-in')} meta={t('1 = low · 5 = high')}>
      <div className="grid gap-x-8 gap-y-3 pt-1 md:grid-cols-3">
        {ANSWERS.map(({ key, name, color }) => {
          const trend = trendOf(
            valuesOf(days, (day) => day.check_in?.[key]),
            today,
            span.days,
          );
          return (
            <div key={key} className="min-w-0">
              <p className="flex items-baseline gap-2 pb-1 pt-2 text-sm">
                {name}
                {trend.stats && (
                  <span className="font-semibold tabular-nums">
                    {oneDecimal(trend.stats.average)}
                  </span>
                )}
                {trend.stats && <span className="text-xs text-mu">{t('on average')}</span>}
              </p>
              <TrendLine
                trend={trend}
                days={span.days}
                name={name}
                color={color}
                format={oneDecimal}
                ticks={SCALE}
                height={110}
              />
            </div>
          );
        })}
      </div>
    </Section>
  );
}
