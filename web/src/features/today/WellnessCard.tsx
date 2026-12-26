import { Link } from 'react-router-dom';
import { useAuth } from '../../auth/AuthProvider';
import { todayString } from '../../lib/format';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { SectionCard } from '../../ui/States';
import { adviceLineOf } from '../../wellness/adviceText';
import { DayDials } from '../../wellness/DayDials';
import { AdviceLine, FromDayLine, PendingLine } from '../../wellness/DayLines';
import { CheckIn } from '../../wellness/CheckIn';
import { answeredLine } from '../../wellness/offerText';
import { latestSent } from '../../wellness/snapshot';
import { useCheckInAsk } from '../../wellness/useCheckIn';
import { useReadinessToday } from '../../wellness/useReadiness';
import { STRIP_DAYS } from '../../wellness/useShownDay';
import { useRecentWellness } from '../../wellness/useWellness';
import { sleepMinutesOf } from '../../wellness/wellnessMath';
import { t } from '../../text/text';

/**
 * Readiness, Sleep and Strain on Home beside the training: of today, or of the newest day the
 * phone sent within two weeks, which it then names. Nothing for a coach on a client's Home.
 */
export function WellnessCard() {
  const { activeClient } = useAuth();
  const { prefs } = usePreferences();
  const shows = prefs.wellnessActive && activeClient === null;
  const days = useRecentWellness(STRIP_DAYS, { enabled: shows }).data?.days;
  const day = latestSent(days);
  const isAnswered = answeredLine(useReadinessToday().data, '') !== null;
  if (!shows || !day) return null;
  const hasReadiness = prefs.scores && day.scores?.readiness != null;
  // Like the app, nothing shows until a day has a score or a night of sleep.
  if (hasReadiness ? !prefs.readinessOnToday : sleepMinutesOf(day) === null) return null;
  const today = todayString();
  return (
    <SectionCard
      title={t('Wellness')}
      actions={
        <Link to="/wellness" className="link text-[13px]">
          {t('The whole day')}
        </Link>
      }
    >
      <div className="space-y-3.5">
        <DayDials
          day={day}
          isToday={day.day === today}
          shows={{ scores: prefs.scores, strain: prefs.trainingLoadShown }}
          isCompact
        />
        <FromDayLine shown={day.day} today={today} />
        {day.day === today && prefs.scores && (
          <>
            {/* Once answered, the training on this page says what came of it. */}
            {!isAnswered && <AdviceLine line={adviceLineOf(day)} />}
            <PendingLine day={day} />
          </>
        )}
      </div>
    </SectionCard>
  );
}

/** The question of the morning on Home, until it is answered or put away. */
export function CheckInQuestion() {
  const today = todayString();
  const { isAsked } = useCheckInAsk(today);
  const { data } = useRecentWellness(STRIP_DAYS, { enabled: isAsked });
  const day = data?.days.find((each) => each.day === today);
  if (!isAsked || !data || day?.check_in) return null;
  return (
    <SectionCard title={t('Check-in')}>
      <CheckIn date={today} day={day} />
    </SectionCard>
  );
}
