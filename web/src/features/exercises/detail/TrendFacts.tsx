import type { ExerciseProgress } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { Change, growthTone } from '../../../stats/Figures';
import { trendText } from '../../../stats/lifts';
import { useUnits } from '../../../stats/useStats';
import { percentChange } from '../../../stats/words';
import { Section } from '../../../ui/Section';
import { Status } from '../../../ui/Status';
import { dayOf } from '../../../stats/moment';
import { t } from '../../../text/text';

/** Where the exercise stands today: its last four weeks, and since when it waits for a best. */
export function TrendFacts({ data }: { data: ExerciseProgress }) {
  const units = useUnits();
  const { trend, stalled } = data;
  if (trend === null && stalled === null) return null;
  return (
    <Section title={t('Now')} meta={t('Last 4 weeks against the 4 before')}>
      {trend && (
        <p className="flex items-baseline justify-between gap-3 border-b border-line py-2.5 text-sm tabular-nums">
          <span>{trendText(trend, units)}</span>
          <Change tone={growthTone(trend.change)}>{percentChange(trend.change)}</Change>
        </p>
      )}
      {stalled && (
        <div className="border-b border-line py-2.5">
          <Status tone="warn">
            {t(
              '{count, plural, one{No new best for {count} week} other{No new best for {count} weeks}}',
              { count: stalled.weeks },
            )}
          </Status>
          <p className="mt-0.5 text-[13px] text-mu">
            {t(
              'Est. 1RM {weight} since {day}, {count, plural, one{{count} session} other{{count} sessions}} after it.',
              {
                weight: formatWeightOf(stalled.best, units.weight),
                day: formatDay(dayOf(stalled.since)),
                count: stalled.sessions_since,
              },
            )}
          </p>
        </div>
      )}
    </Section>
  );
}
