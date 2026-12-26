import { ChevronRight } from 'lucide-react';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type {
  StrengthTrend,
  TrainingInsight,
  TrainingOverTime,
  TrainingProgress,
} from '../../../api/types';
import { Change, growthTone } from '../../../stats/Figures';
import { trendText } from '../../../stats/lifts';
import { MetricChart, MetricTabs } from '../../../stats/MetricChart';
import type { Metric } from '../../../stats/metrics';
import { exercisePath } from '../../../stats/opens';
import { usePeriod, useUnits } from '../../../stats/useStats';
import { percentChange } from '../../../stats/words';
import { ChartEmpty } from '../../../ui/charts/ChartParts';
import { Section } from '../../../ui/Section';
import { insightLine } from './insightText';
import { GOAL_NAMES, verdictText } from './verdictText';
import { t } from '../../../text/text';

/** The goal and what the last weeks say of it. */
export function VerdictLine({
  progress,
  showLink,
}: {
  progress: TrainingProgress;
  showLink: boolean;
}) {
  const unit = useUnits().weight;
  const verdict = verdictText(progress, unit);
  const goal = progress.goal ? (GOAL_NAMES[progress.goal] ?? progress.goal) : null;
  if (!verdict) return null;
  return (
    <div className="flex flex-wrap items-baseline justify-between gap-x-6 gap-y-1">
      <p className="min-w-0 text-sm">
        <span className="text-[15px] font-semibold">{verdict.title}</span>
        <span className="text-mu"> · {verdict.body}</span>
      </p>
      <p className="text-[13px] text-mu">
        {goal ? t('Goal: {goal}', { goal }) : t('Goal: none set')}
        {showLink && (
          <Link to="/profile" className="link ml-2">
            {goal ? t('Change') : t('Pick')}
          </Link>
        )}
      </p>
    </div>
  );
}

const SHOWN: readonly Metric[] = ['workouts', 'seconds', 'sets', 'volume', 'records', 'adherence'];

export function TrainingFigures({ training }: { training: TrainingOverTime }) {
  const [metric, setMetric] = useState<Metric>('sets');
  const shown = metric === 'adherence' && training.totals.planned === 0 ? 'sets' : metric;
  return (
    <section aria-label={t('Training')} className="min-w-0">
      <MetricTabs training={training} metrics={SHOWN} value={shown} onChange={setMetric} />
      <div className="mt-4">
        <MetricChart training={training} metric={shown} />
      </div>
    </section>
  );
}

/** What the numbers of the period say; the section is left out when nothing stands out. */
export function InsightsSection({ insights }: { insights: readonly TrainingInsight[] }) {
  const units = useUnits();
  const { link } = usePeriod();
  if (insights.length === 0) return null;
  return (
    <Section title={t('What stands out')}>
      <ul>
        {insights.map((insight) => {
          const line = insightLine(insight, units);
          return (
            <li key={line.key} className="border-b border-line">
              <Link
                to={link(line.to)}
                className="grid grid-cols-[6.5rem_minmax(0,1fr)_16px] items-center gap-3 py-2.5 text-sm hover:bg-hover"
              >
                <span className="font-semibold tabular-nums">{line.figure}</span>
                <span>{line.text}</span>
                <ChevronRight size={16} className="text-li" aria-hidden />
              </Link>
            </li>
          );
        })}
      </ul>
    </Section>
  );
}

export function KeyLiftsSection({ lifts }: { lifts: readonly StrengthTrend[] }) {
  const units = useUnits();
  const { link } = usePeriod();
  return (
    <Section
      title={t('Key lifts')}
      meta={t('Last 4 weeks against the 4 before')}
      actions={
        <Link to={link('/progress?view=exercises')} className="link text-[13px]">
          {t('All exercises')}
        </Link>
      }
    >
      {lifts.length === 0 && (
        <ChartEmpty>{t('Do the same lifts for a few weeks to see how they move.')}</ChartEmpty>
      )}
      <ul>
        {lifts.map((lift) => (
          <li key={lift.exercise_id} className="border-b border-line">
            <Link
              to={link(exercisePath(lift.exercise_id))}
              className="grid grid-cols-[minmax(0,1fr)_3.5rem] items-center gap-x-4 py-2.5 text-sm hover:bg-hover lg:grid-cols-[minmax(0,1fr)_minmax(0,1fr)_3.5rem]"
            >
              <span className="truncate font-medium">{lift.exercise_name ?? lift.exercise_id}</span>
              <span className="row-start-2 truncate text-[13px] tabular-nums text-mu lg:col-start-2 lg:row-start-1">
                {trendText(lift, units)}
              </span>
              <span className="text-right">
                <Change tone={growthTone(lift.change)}>{percentChange(lift.change)}</Change>
              </span>
            </Link>
          </li>
        ))}
      </ul>
    </Section>
  );
}
