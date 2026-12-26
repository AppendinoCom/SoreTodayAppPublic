import type { WellnessDay } from '../../../api/types';
import { addDays, todayString } from '../../../lib/format';
import type { AppPrefsWeb } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { PageColumns } from '../../../ui/PageColumns';
import { ErrorState, PageLoader } from '../../../ui/States';
import { AgeSection } from '../../../wellness/AgeSection';
import { FromDayLine } from '../../../wellness/DayLines';
import { LoadSection } from '../../../wellness/LoadSection';
import { MarkersSection } from '../../../wellness/MarkersSection';
import { hasData } from '../../../wellness/snapshot';
import { nightGap } from '../../../wellness/trendGaps';
import { nightsOf } from '../../../wellness/trendPoints';
import { useShownDay } from '../../../wellness/useShownDay';
import { dayOf, useRecentWellness } from '../../../wellness/useWellness';
import { NothingYet } from '../NothingYet';
import { useSpan } from '../useSpan';
import { DaysTable } from './DaysTable';
import { CheckInTrends, ScoreTrend, StrainTrend, type TrendProps } from './ScoreTrends';
import { SleepTiming } from './SleepTiming';
import { WeightTrend } from './WeightTrend';
import { t } from '../../../text/text';

/** Enough days for the newest normal range also when the range shown is a week. */
const LEAST_DAYS = 30;

type TrendsProps = ReturnType<typeof useSpan> & { shown: WellnessDay | undefined };

interface MainProps extends TrendProps {
  prefs: AppPrefsWeb;
  bank: number | null;
}

function TrendsMain({ days, today, span, prefs, bank }: MainProps) {
  const from = addDays(today, 1 - span.days);
  const props = { days, today, span };
  const inRange = days.filter((day) => day.day >= from && hasData(day));
  return (
    <>
      {prefs.scores && (
        <>
          <ScoreTrend {...props} score="readiness" title={t('Readiness')} color="var(--ac)" />
          <ScoreTrend {...props} score="sleep" title={t('Sleep score')} color="var(--pu)" />
        </>
      )}
      {prefs.trainingLoadShown && <StrainTrend {...props} />}
      {prefs.sleepShown && (
        <SleepTiming
          nights={nightsOf(days, from)}
          from={from}
          days={span.days}
          bank={bank}
          none={nightGap(days, from)}
        />
      )}
      {prefs.checkInShown && <CheckInTrends {...props} />}
      {inRange.length > 0 && <DaysTable days={inRange} />}
    </>
  );
}

/** What stands now beside the trends: the newest day's markers, load and age, and the weight. */
function TrendsAside({
  shown,
  prefs,
  ...range
}: Omit<TrendProps, 'days'> & { shown: WellnessDay | undefined; prefs: AppPrefsWeb }) {
  const { load, age } = shown?.scores ?? {};
  return (
    <>
      {shown && prefs.biomarkersShown && <MarkersSection day={shown} />}
      <WeightTrend {...range} unit={prefs.weightUnit} />
      {shown && prefs.trainingLoadShown && load && <LoadSection load={load} day={shown.day} />}
      {prefs.biologicalAgeShown && age && <AgeSection age={age} />}
    </>
  );
}

function Trends({ shown, picker, span }: TrendsProps) {
  const { prefs } = usePreferences();
  const today = todayString();
  const query = useRecentWellness(Math.max(span.days, LEAST_DAYS), {
    details: 'sleepDetails,strain,normals',
  });
  if (query.isPending) return <PageLoader label={t('Loading the trends…')} />;
  if (query.isError) {
    return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  }
  const range = { today, span, prefs };
  const bank = shown?.scores?.sleepDetails?.bank ?? null;
  return (
    <div className="space-y-5 lg:space-y-7">
      {picker}
      {shown && <FromDayLine shown={shown.day} today={today} />}
      <PageColumns
        main={<TrendsMain {...range} days={query.data.days} bank={bank} />}
        aside={<TrendsAside {...range} shown={shown} />}
      />
    </div>
  );
}

/** Wellness over a week up to half a year, and what stands now beside it. */
export function TrendsView() {
  const span = useSpan();
  const now = useShownDay(null, todayString());
  if (now.isEmpty) return <NothingYet />;
  return <Trends {...span} shown={now.isPending ? undefined : dayOf(now.days, now.day)} />;
}
