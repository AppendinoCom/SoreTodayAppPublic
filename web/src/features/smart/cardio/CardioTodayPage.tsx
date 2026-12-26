import { CalendarCheck } from 'lucide-react';
import { useState } from 'react';
import { Link, Navigate } from 'react-router-dom';
import type { CardioToday, SuggestedCardio } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { CardioWeekPanel } from '../../../cardio/CardioWeek';
import type { ActivityId, CardioCatalogue } from '../../../cardio/types';
import { useCardioCatalogue, useCardioWeek } from '../../../cardio/useCardio';
import { LOG_PAST_PATH } from '../../../history/LogPastWorkout';
import type { DistanceUnit } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { NoticeLine } from '../../../ui/NoticeLine';
import { PageColumns } from '../../../ui/PageColumns';
import { ErrorState, PageHeader, PageLoader } from '../../../ui/States';
import { InProgress } from '../SmartDay';
import { dayWord, plannedTitle } from '../smartText';
import { usePlanNames } from '../usePlanNames';
import { cardioAdviceText } from './cardioTodayText';
import { FreeSession } from './FreeSession';
import { SuggestedSession } from './SuggestedSession';
import { useCardioToday } from './useCardioToday';
import { t } from '../../../text/text';

const TITLE = t('Cardio');

/** Once today is covered: nothing, more of it today, or the session of the next cardio day. */
type Shown = 'none' | 'more' | 'next';

/** Today has its cardio: when the next one is, and the two ways on from here. */
function Covered({
  data,
  shown,
  onShow,
}: {
  data: CardioToday;
  shown: Shown;
  onShow: (shown: Shown) => void;
}) {
  const names = usePlanNames();
  const { advice, today } = data;
  const when = dayWord(advice.day, today);
  const toggle = (to: Shown) => () => onShow(shown === to ? 'none' : to);
  const quiet = 'btn btn-secondary btn-sm';
  return (
    <NoticeLine
      icon={CalendarCheck}
      ruled={shown !== 'none'}
      actions={
        <>
          <button type="button" className={quiet} onClick={toggle('more')}>
            {shown === 'more' ? t('Hide it') : t('Add cardio today')}
          </button>
          <button type="button" className={quiet} onClick={toggle('next')}>
            {shown === 'next' ? t('Hide it') : t('See the session for {when}', { when })}
          </button>
        </>
      }
    >
      {cardioAdviceText(data, names.catalogue)}{' '}
      {advice.planned &&
        t('Next: {workout} · {when}.', {
          workout: plannedTitle(advice.planned, names),
          when,
        })}
    </NoticeLine>
  );
}

/** The week's cardio and where the rest of it is. */
function Aside({ today, catalogue }: { today: string; catalogue: CardioCatalogue }) {
  const week = useCardioWeek(today);
  const links = [
    { label: t('Log a past workout'), to: LOG_PAST_PATH },
    { label: t('Cardio progress'), to: '/progress/cardio' },
    { label: t('Cardio settings'), to: '/profile/cardio' },
  ];
  return (
    <>
      {week.data && <CardioWeekPanel week={week.data} activities={catalogue.activities} />}
      <p className="flex flex-wrap gap-x-4 gap-y-1 text-[13.5px]">
        {links.map(({ label, to }) => (
          <Link key={to} to={to} className="link">
            {label}
          </Link>
        ))}
      </p>
    </>
  );
}

/** The session on the page: today's, or what was asked for once today is covered. */
const sessionOf = (data: CardioToday, shown: Shown): SuggestedCardio | null =>
  data.suggestion ?? (shown === 'more' ? data.more_today : shown === 'next' ? data.next : null);

interface LoadedProps {
  data: CardioToday;
  catalogue: CardioCatalogue;
  unit: DistanceUnit;
  picked: ActivityId | null;
  onPick: (activity: ActivityId | null) => void;
  /** Another session is on its way. */
  busy: boolean;
}

function Loaded({ data, catalogue, unit, picked, onPick, busy }: LoadedProps) {
  const [shown, setShown] = useState<Shown>('none');
  const { advice, today, activities: offered } = data;
  const { activities } = catalogue;
  const session = sessionOf(data, shown);
  const running = advice.workout_id;
  const usual = (data.suggestion ?? data.more_today)?.activity;
  return (
    <>
      <PageHeader title={TITLE} />
      {running !== null ? (
        <InProgress workoutId={running} />
      ) : (
        <div className="space-y-4" aria-busy={busy}>
          {data.suggestion === null ? (
            <Covered {...{ data, shown }} onShow={setShown} />
          ) : (
            <p className="text-[13.5px] text-mu">{cardioAdviceText(data, catalogue)}</p>
          )}
          <PageColumns
            main={
              <>
                {session && (
                  <SuggestedSession
                    {...{ session, activities, offered, picked, onPick, unit, today, busy }}
                  />
                )}
                <FreeSession {...{ usual, offered, activities, unit }} />
              </>
            }
            aside={<Aside {...{ today, catalogue }} />}
          />
        </div>
      )}
    </>
  );
}

function Cardio() {
  const { prefs } = usePreferences();
  const [picked, setPicked] = useState<ActivityId | null>(null);
  const today = useCardioToday(picked);
  const catalogue = useCardioCatalogue();
  if (today.data && catalogue.data)
    return (
      <Loaded
        {...{ data: today.data, catalogue: catalogue.data, picked, onPick: setPicked }}
        unit={prefs.distanceUnit}
        busy={today.isPlaceholderData}
      />
    );
  const failed = today.isError ? today : catalogue.isError ? catalogue : null;
  return (
    <>
      <PageHeader title={TITLE} />
      {failed ? (
        <ErrorState error={failed.error} onRetry={() => void failed.refetch()} />
      ) : (
        <PageLoader label={t('Loading cardio…')} />
      )}
    </>
  );
}

/** Cardio for today: the lifter's own, never a client's. */
export function CardioTodayPage() {
  const { activeClient } = useAuth();
  return activeClient === null ? <Cardio /> : <Navigate to="/workouts/plan" replace />;
}
