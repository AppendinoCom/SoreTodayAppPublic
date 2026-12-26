import type { MeasureSeries } from '../../../api/types';
import { formatDay, formatMonthDay, formatNumber, parseDay } from '../../../lib/format';
import { useOpens } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { ChartEmpty, SERIES_COLORS } from '../../../ui/charts/ChartParts';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { measuredDays, measureName, measureUnit, shownMeasure } from '../../../stats/measures';
import { t } from '../../../text/text';

/** The course of a measurement, or of both sides of a limb, since `from`. */
export function MeasureChart({
  title,
  series,
  from,
  height = 150,
}: {
  title: string;
  series: readonly MeasureSeries[];
  from: string;
  height?: number;
}) {
  const unit = useUnits().weight;
  const opens = useOpens();
  const kind = series[0]?.kind;
  const days = measuredDays(series, from);
  if (kind === undefined) return null;
  if (days.length === 0) return <ChartEmpty>{t('Not measured in this period.')}</ChartEmpty>;
  const inUnit = measureUnit(kind, unit);
  return (
    <TrendChart
      label={title}
      points={days.map(({ day, values }) => ({
        key: day,
        time: parseDay(day).getTime(),
        label: formatMonthDay(day),
        title: formatDay(day),
        values: values.map((value) => (value === null ? null : shownMeasure(kind, value, unit))),
        opens: opens.measurement(
          series[values.findIndex((value) => value !== null)]?.kind ?? kind,
          day,
        ),
      }))}
      series={series.map((entry, index) => ({
        name: measureName(entry.kind),
        color: SERIES_COLORS[index] ?? 'var(--ac)',
        shape: 'both',
      }))}
      format={(value) => `${formatNumber(value)} ${inUnit}`}
      unit={inUnit}
      minSpan={1}
      height={height}
    />
  );
}
