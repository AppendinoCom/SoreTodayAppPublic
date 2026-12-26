import { useNavigate } from 'react-router-dom';
import { todayString } from '../../lib/format';
import type { WellnessDay } from '../../api/types';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageLoader } from '../../ui/States';
import { FromDayLine } from '../../wellness/DayLines';
import { EnergySection } from '../../wellness/EnergySection';
import { hasNight } from '../../wellness/tonight';
import { useShownDay, useToday, type ShownDay } from '../../wellness/useShownDay';
import { dayOf, useBodyWeights } from '../../wellness/useWellness';
import { ActivityTodayCard } from './ActivityToday';
import { OpenWorkoutToday } from './OpenWorkoutToday';
import {
  BodyTodayCard,
  CheckInCard,
  DayHeroCard,
  TodayWeekCard,
  TonightCard,
} from './WellnessTodayCards';
import { t } from '../../text/text';

type DayOrNone = WellnessDay | undefined;

/**
 * The day's scores, the check-in and the week. While the scores are of an older day, today's
 * check-in stands over them on its own.
 */
function MainCards({ shown, now, today }: { shown: ShownDay; now: DayOrNone; today: string }) {
  const navigate = useNavigate();
  const { prefs } = usePreferences();
  const isBehind = !shown.isEmpty && shown.day !== today;
  const checkIn = prefs.checkInShown && <CheckInCard day={now} isApart={isBehind} />;
  return (
    <>
      <OpenWorkoutToday />
      {isBehind && checkIn}
      {isBehind && <FromDayLine shown={shown.day} today={today} />}
      <DayHeroCard day={dayOf(shown.days, shown.day)} isToday={shown.day === today} prefs={prefs} />
      {!isBehind && checkIn}
      <TodayWeekCard
        days={shown.days}
        selected={shown.day}
        onSelect={(selected) => void navigate(`/wellness?day=${selected}`)}
      />
    </>
  );
}

/** Home of the Wellness focus: today, or the newest day the phone sent until today is here. */
export function WellnessTodayBody() {
  const { prefs } = usePreferences();
  const today = todayString();
  const shown = useShownDay(null, today);
  const now = useToday(today);
  const latestWeight = useBodyWeights(30).data?.weigh_ins[0];
  if (shown.isPending) return <PageLoader label={t('Loading your day…')} />;
  if (shown.error) return <ErrorState error={shown.error} onRetry={shown.refetch} />;
  const { energy, readiness } = now?.scores ?? {};
  return (
    <PageColumns
      main={<MainCards shown={shown} now={now} today={today} />}
      aside={
        <>
          {prefs.scores && prefs.energyShown && energy && readiness != null && (
            <EnergySection energy={energy} readiness={readiness} countsPlan={false} isCard />
          )}
          {prefs.tonightShown && shown.days.some(hasNight) && <TonightCard />}
          {prefs.activityShown && <ActivityTodayCard day={now} />}
          <BodyTodayCard day={now} latestWeight={latestWeight} prefs={prefs} />
        </>
      }
    />
  );
}
