import { useSearchParams } from 'react-router-dom';
import type { MusclesOverTime, WellnessDay } from '../../../api/types';
import { formatLongDay, todayString } from '../../../lib/format';
import type { AppPrefsWeb } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { RecoverySection } from '../../../stats/RecoverySection';
import { useStats } from '../../../stats/useStats';
import { PageColumns } from '../../../ui/PageColumns';
import { ErrorState, PageLoader } from '../../../ui/States';
import { adviceLineOf } from '../../../wellness/adviceText';
import { useDesktop } from '../../../ui/useDesktop';
import { AgeSection } from '../../../wellness/AgeSection';
import { DayDials } from '../../../wellness/DayDials';
import { AdviceLine, FromDayLine, PendingLine } from '../../../wellness/DayLines';
import { EnergySection } from '../../../wellness/EnergySection';
import { LoadSection } from '../../../wellness/LoadSection';
import { MarkersSection } from '../../../wellness/MarkersSection';
import { hasData } from '../../../wellness/snapshot';
import { answeredLine } from '../../../wellness/offerText';
import { useReadinessToday } from '../../../wellness/useReadiness';
import { useShownDay, useToday } from '../../../wellness/useShownDay';
import { dayOf } from '../../../wellness/useWellness';
import { NothingYet } from '../NothingYet';
import { CheckInSection, TodaysCheckIn } from './CheckInSection';
import { DayPicker } from './DayPicker';
import { ReadinessSection } from './ReadinessSection';
import { SleepSection } from './SleepSection';
import { StrainSection } from './StrainSection';
import { t } from '../../../text/text';

interface DayProps {
  day: WellnessDay;
  isToday: boolean;
  prefs: AppPrefsWeb;
}

/** What the day's numbers are made of. */
function DayMain({ day, isToday, prefs }: DayProps) {
  const { scores } = day;
  const isWide = useDesktop();
  // The answer to what Readiness asked stands in for its advice.
  const answered = answeredLine(useReadinessToday().data, t('Your session'));
  return (
    <>
      <div className="space-y-4">
        <DayDials
          day={day}
          isToday={isToday}
          shows={{ scores: prefs.scores, strain: prefs.trainingLoadShown }}
          isCompact={!isWide}
        />
        {prefs.scores && <AdviceLine line={(isToday ? answered : null) ?? adviceLineOf(day)} />}
        {prefs.scores && <PendingLine day={day} />}
      </div>
      {prefs.scores && <ReadinessSection day={day} />}
      {prefs.sleepShown && <SleepSection day={day} isToday={isToday} showsScores={prefs.scores} />}
      {prefs.trainingLoadShown && <StrainSection day={day} />}
      {prefs.trainingLoadShown && scores?.load && <LoadSection load={scores.load} day={day.day} />}
    </>
  );
}

/** The muscles right now, by the server: the same numbers as in Progress. */
function MuscleRecovery() {
  const muscles = useStats<MusclesOverTime>('/v1/stats/muscles', { weeks: 4 }).data;
  if (!muscles) return null;
  return <RecoverySection muscles={muscles.muscles} title={t('Muscle recovery')} />;
}

function DayAside({ day, isToday, prefs }: DayProps) {
  const energy = isToday && prefs.scores && prefs.energyShown ? day.scores?.energy : null;
  const readiness = day.scores?.readiness;
  return (
    <>
      {energy && readiness != null && (
        <EnergySection
          energy={energy}
          readiness={readiness}
          countsPlan={prefs.focus === 'workouts'}
        />
      )}
      {prefs.checkInShown && <CheckInSection date={day.day} day={day} />}
      {isToday && prefs.muscleRecoveryShown && <MuscleRecovery />}
      {prefs.biomarkersShown && <MarkersSection day={day} />}
      {prefs.biologicalAgeShown && day.scores?.age && <AgeSection age={day.scores.age} />}
    </>
  );
}

/** One day of Wellness as the phone worked it out; the day is in the address. */
export function DayView() {
  const { prefs } = usePreferences();
  const [params, setParams] = useSearchParams();
  const today = todayString();
  const asked = params.get('day');
  const shown = useShownDay(asked, today);
  const now = useToday(today);
  if (shown.isEmpty) return <NothingYet />;
  const day = dayOf(shown.days, shown.day);
  // Without a day picked the page is today's, until the phone sends it with an older day's numbers.
  const isBehind = asked === null && shown.day !== today;
  const select = (next: string) => setParams(next === today ? { view: 'day' } : { day: next });
  return (
    <div className="space-y-5 lg:space-y-7">
      <DayPicker days={shown.days} selected={shown.day} today={today} onSelect={select} />
      {shown.isPending ? (
        <PageLoader label={t('Loading the day…')} />
      ) : shown.error ? (
        <ErrorState error={shown.error} onRetry={shown.refetch} />
      ) : (
        <>
          {isBehind && prefs.checkInShown && <TodaysCheckIn day={now} />}
          {isBehind && <FromDayLine shown={shown.day} today={today} />}
          {day && hasData(day) ? (
            <PageColumns
              main={<DayMain day={day} isToday={day.day === today} prefs={prefs} />}
              aside={<DayAside day={day} isToday={day.day === today} prefs={prefs} />}
            />
          ) : (
            <>
              <p className="text-sm text-mu">
                {t('Nothing was recorded on {day}.', { day: formatLongDay(shown.day) })}
              </p>
              {prefs.checkInShown && shown.day <= today && (
                <CheckInSection date={shown.day} day={day} />
              )}
            </>
          )}
        </>
      )}
    </div>
  );
}
