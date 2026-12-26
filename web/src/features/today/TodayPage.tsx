import { Link, Navigate } from 'react-router-dom';
import { TodayCoachNotes } from '../../coaching/TodayCoachNotes';
import { GymSwitch } from '../../gyms/GymSwitch';
import { useLogPastDialog } from '../../history/LogPastWorkout';
import { formatLongDay, todayString } from '../../lib/format';
import { StartButton } from '../../live/start/StartButton';
import { useStart } from '../../live/start/startContext';
import { useWellnessFocus } from '../../prefs/useWellnessFocus';
import { CARDIO_PATH, SMART_PATH } from '../../smart/smartPath';
import { SETUP_PATH, useSetupStanding } from '../../start/gettingStarted';
import { Menu } from '../../ui/Menu';
import { PageHeader, PageLoader } from '../../ui/States';
import { useDesktop, useWideDesktop } from '../../ui/useDesktop';
import { HomeDesktop } from './HomeDesktop';
import { WellnessTodayBody } from './WellnessTodayBody';
import { WorkoutTodayBody } from './WorkoutTodayBody';
import { t } from '../../text/text';

const EMPTY = { from: 'empty' } as const;

/** What the top bar has no room for: always the past, and an empty start on a narrower window. */
function MoreActions({ onLogPast }: { onLogPast: () => void }) {
  const start = useStart();
  const isWide = useWideDesktop();
  return (
    <Menu
      label={t('More ways to train')}
      items={[
        ...(start && !isWide
          ? [{ label: t('Start empty workout'), onSelect: () => start.start(EMPTY) }]
          : []),
        { label: t('Log a past workout'), onSelect: onLogPast },
      ]}
    />
  );
}

function HomeActions() {
  const trains = useStart() !== null;
  const isWide = useWideDesktop();
  const past = useLogPastDialog();
  return (
    <>
      <GymSwitch />
      {trains && (
        <>
          <Link to={SMART_PATH} className="btn btn-secondary">
            {t('Smart workout')}
          </Link>
          <Link to={CARDIO_PATH} className="btn btn-secondary">
            {t('Cardio')}
          </Link>
        </>
      )}
      {isWide && (
        <StartButton
          request={EMPTY}
          label={t('Start empty workout')}
          className="btn btn-secondary"
        />
      )}
      <MoreActions onLogPast={past.open} />
      {past.dialog}
    </>
  );
}

/** Today: Home on the desktop, the app's Today below `lg`. */
export function TodayPage() {
  const standing = useSetupStanding();
  if (standing === 'unknown') return <PageLoader label={t('Loading today…')} />;
  // A new account answers the first questions before there is anything to show here.
  return standing === 'ahead' ? <Navigate to={SETUP_PATH} replace /> : <Today />;
}

function Today() {
  const desktop = useDesktop();
  const wellnessFocus = useWellnessFocus();
  const training = desktop ? <HomeDesktop /> : <WorkoutTodayBody />;
  return (
    <>
      <PageHeader
        overline={formatLongDay(todayString())}
        title={t('Today')}
        desktopTitle={t('Home')}
        actions={wellnessFocus ? undefined : desktop ? <HomeActions /> : <GymSwitch />}
      />
      {(wellnessFocus || !desktop) && <TodayCoachNotes />}
      {wellnessFocus ? <WellnessTodayBody /> : training}
    </>
  );
}
