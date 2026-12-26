import type { TrainingOverTime } from '../api/types';
import { BarChart } from '../ui/charts/BarChart';
import { cn } from '../ui/cn';
import { comparison, METRIC, metricPoints, type Metric } from './metrics';
import { useOpens } from './opens';
import { isMonthly } from './period';
import { useUnits } from './useStats';
import { t } from '../text/text';

/**
 * The main numbers of a period, each a button that shows its own course: the picked one is
 * underlined and drawn below by `MetricChart`.
 */
export function MetricTabs({
  training,
  metrics,
  value,
  onChange,
}: {
  training: TrainingOverTime;
  metrics: readonly Metric[];
  value: Metric;
  onChange: (metric: Metric) => void;
}) {
  const unit = useUnits().weight;
  const { totals, before, period } = training;
  const detail = (metric: Metric) => comparison(metric, totals, before, period, unit)?.text ?? null;
  const hasDetails = before !== null;
  return (
    <div className="@container">
      <div
        role="tablist"
        aria-label={t('Figures of the period')}
        className="grid grid-cols-2 gap-x-6 gap-y-2 @lg:grid-cols-3 @min-[740px]:flex @min-[740px]:flex-wrap @min-[740px]:gap-x-7"
      >
        {metrics.map((metric) => {
          const shown = METRIC[metric].figure(totals, unit);
          if (shown === null) return null;
          const active = metric === value;
          return (
            <button
              key={metric}
              type="button"
              role="tab"
              aria-selected={active}
              className={cn(
                'min-w-0 border-b-2 pb-2 text-left',
                active ? 'border-tx' : 'border-transparent hover:border-line-strong',
              )}
              onClick={() => onChange(metric)}
            >
              <span className="block truncate text-xs text-mu">{METRIC[metric].label}</span>
              <span className="block whitespace-nowrap text-[19px] font-semibold leading-snug tabular-nums lg:text-figure">
                {shown}
              </span>
              {hasDetails && (
                <span className="block truncate text-xs tabular-nums text-mu">
                  {detail(metric) ?? '\u00a0'}
                </span>
              )}
            </button>
          );
        })}
      </div>
    </div>
  );
}

export function MetricChart({
  training,
  metric,
  height = 220,
}: {
  training: TrainingOverTime;
  metric: Metric;
  height?: number;
}) {
  const unit = useUnits().weight;
  const opens = useOpens();
  const info = METRIC[metric];
  return (
    <BarChart
      label={
        isMonthly(training.series)
          ? t('{metric} per month', { metric: info.label })
          : t('{metric} per week', { metric: info.label })
      }
      points={metricPoints(metric, training.series, unit, training.period.to, opens)}
      series={info.series}
      format={(value) => info.format(value, unit)}
      unit={info.axisUnit?.(unit)}
      whole={info.isCount ?? false}
      height={height}
    />
  );
}
