import type { BodyWeightTrend } from '../../../api/types';
import { formatDay, formatMonthDay, formatNumber, parseDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { shownWeight } from '../../../stats/metrics';
import { useOpens } from '../../../stats/opens';
import { useUnits } from '../../../stats/useStats';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { TrendChart } from '../../../ui/charts/TrendChart';
import { Section } from '../../../ui/Section';
import { isGoalNear } from '../weightText';
import { t, tc } from '../../../text/text';

/** The weigh-ins as dots and the course of their average as the line. */
export function WeightChart({ data }: { data: BodyWeightTrend }) {
  const unit = useUnits().weight;
  const opens = useOpens();
  const { points, goal } = data;
  const isGoalShown =
    goal !== null &&
    isGoalNear(
      goal.goal,
      points.map((point) => point.kilograms),
    );
  return (
    <Section title={tc('chart', 'Course')}>
      {points.length === 0 ? (
        <ChartEmpty>{t('No weigh-in in this period.')}</ChartEmpty>
      ) : (
        <div className="pt-3">
          <TrendChart
            label={t('Body weight')}
            points={points.map((point) => ({
              key: point.id,
              time: parseDay(point.day).getTime(),
              label: formatMonthDay(point.day),
              title: formatDay(point.day),
              values: [shownWeight(point.kilograms, unit), shownWeight(point.average, unit)],
              opens: opens.weighIn(point.day),
            }))}
            series={[
              { name: t('Weigh-in'), color: 'var(--li)', shape: 'dots' },
              { name: t('7-day average'), color: 'var(--ac)', shape: 'line' },
            ]}
            format={(value) => `${formatNumber(value)} ${unit}`}
            unit={unit}
            minSpan={1}
            height={260}
            reference={
              isGoalShown
                ? {
                    value: shownWeight(goal.goal, unit),
                    label: t('Goal {weight}', { weight: formatWeightOf(goal.goal, unit) }),
                  }
                : undefined
            }
          />
        </div>
      )}
    </Section>
  );
}
