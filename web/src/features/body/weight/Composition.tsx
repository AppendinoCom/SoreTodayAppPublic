import type { BodyMeasurementTrend } from '../../../api/types';
import { formatDay, formatMonthDay, formatNumber, parseDay } from '../../../lib/format';
import { periodQuery } from '../../../stats/period';
import { shownWeight } from '../../../stats/metrics';
import { useOpens } from '../../../stats/opens';
import { usePeriod, useStats, useUnits } from '../../../stats/useStats';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { Section } from '../../../ui/Section';
import { weightChange } from '../weightText';
import { t } from '../../../text/text';

type Day = BodyMeasurementTrend['composition'][number];

const PARTS = [
  { key: 'lean_mass', title: t('Lean mass') },
  { key: 'fat_mass', title: t('Fat mass') },
] as const satisfies readonly { key: keyof Day; title: string }[];

/** Lean and fat mass on the days that have both a weigh-in and a body fat; hidden without any. */
export function Composition() {
  const unit = useUnits().weight;
  const opens = useOpens();
  const { period } = usePeriod();
  const query = useStats<BodyMeasurementTrend>('/v1/body-measurements/trend', periodQuery(period));
  const days = (query.data?.composition ?? []).filter(
    (day) => day.day >= (query.data?.period.from ?? ''),
  );
  const first = days[0];
  const last = days.at(-1);
  if (!first || !last) return null;
  return (
    <Section
      title={t('Body composition')}
      meta={t(
        '{count, plural, one{Weight times body fat, on the day that has both} other{Weight times body fat, on {count} days that have both}}',
        { count: days.length },
      )}
    >
      <div className="grid gap-x-10 gap-y-6 pt-3 sm:grid-cols-2 [&>*]:min-w-0">
        {PARTS.map(({ key, title }) => (
          <div key={key}>
            <p className="mb-1 flex items-baseline justify-between gap-3 text-[13px] tabular-nums">
              <span className="font-medium">{title}</span>
              <span className="text-mu">
                {formatNumber(shownWeight(last[key], unit))} {unit}
                {days.length > 1 && `, ${weightChange(last[key] - first[key], unit)}`}
              </span>
            </p>
            <TrendChart
              label={title}
              points={days.map((day) => ({
                key: day.day,
                time: parseDay(day.day).getTime(),
                label: formatMonthDay(day.day),
                title: formatDay(day.day),
                values: [shownWeight(day[key], unit)],
                note: t('{percent} % body fat', { percent: formatNumber(day.body_fat) }),
                opens: opens.measurement('body_fat', day.day),
              }))}
              series={[{ name: title, color: 'var(--ac)', shape: 'both' }]}
              format={(value) => `${formatNumber(value)} ${unit}`}
              unit={unit}
              minSpan={1}
              height={140}
            />
          </div>
        ))}
      </div>
    </Section>
  );
}
