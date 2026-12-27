import { useEffect, useState, type ReactNode } from 'react';
import { Outlet, useLocation, useNavigate } from 'react-router-dom';
import { useAuth } from '../auth/AuthProvider';
import { ActiveClientBanner } from '../coaching/CoachBanner';
import { useCoachNotifications, useCoachProfile } from '../coaching/useCoaching';
import { hostedWeb } from '../hosted';
import type { AppTab } from '../prefs/appPrefs';
import { LiveProvider } from '../live/LiveProvider';
import { isTrainingPath } from '../live/kept/livePath';
import { useMayTrain } from '../live/liveContext';
import { RunningBand } from '../live/RunningBand';
import { useRunningWorkout } from '../live/useLiveWorkout';
import { usePreferences } from '../prefs/PreferencesProvider';
import { SETUP_PATH } from '../start/gettingStarted';
import { cn } from '../ui/cn';
import { PageLoader } from '../ui/States';
import { TopBarProvider } from '../ui/TopBar';
import { CommandPalette } from './palette/CommandPalette';
import { isHiddenPath, shownTabs } from './shell/hiddenPath';
import { MobileHeader, MobileTabBar } from './shell/MobileChrome';
import { navGroups, type NavGroup } from './shell/nav';
import { OpeningError } from './shell/OpeningError';
import { Sidebar } from './shell/Sidebar';
import { t } from '../text/text';

/** ⌘K / Ctrl+K opens and closes the palette anywhere in the portal. */
function usePaletteShortcut(toggle: () => void) {
  useEffect(() => {
    const listener = (event: KeyboardEvent) => {
      if (!(event.metaKey || event.ctrlKey) || event.altKey || event.shiftKey) return;
      if (event.key.toLowerCase() !== 'k') return;
      event.preventDefault();
      toggle();
    };
    window.addEventListener('keydown', listener);
    return () => window.removeEventListener('keydown', listener);
  }, [toggle]);
}

function SkipLink() {
  return (
    <a
      href="#content"
      className="sr-only focus:not-sr-only focus:fixed focus:left-3 focus:top-3 focus:z-[80] focus:rounded-control focus:bg-card focus:px-4 focus:py-2.5 focus:text-sm focus:font-semibold focus:shadow-[var(--shadow-float)]"
    >
      {t('Skip to content')}
    </a>
  );
}

/** The workout going on, on every page but its own. */
function RunningElsewhere() {
  const training = isTrainingPath(useLocation().pathname);
  const workout = useRunningWorkout(!training);
  return workout && !training ? <RunningBand workout={workout} /> : null;
}

interface ShellFrameProps {
  tabs: AppTab[];
  groups: readonly NavGroup[];
  /** The account's own settings: not while a coach acts for a client. */
  showSettings: boolean;
  unread: number;
  banner: ReactNode;
  children: ReactNode;
}

function ShellFrame({ tabs, groups, showSettings, unread, banner, children }: ShellFrameProps) {
  const [topBar, setTopBar] = useState<HTMLElement | null>(null);
  const [finding, setFinding] = useState(false);
  const [toggleFinding] = useState(() => () => setFinding((open) => !open));
  usePaletteShortcut(toggleFinding);
  const training = isTrainingPath(useLocation().pathname);
  const mayTrain = useMayTrain();
  return (
    <div className="flex min-h-screen flex-col lg:grid lg:grid-cols-[224px_minmax(0,1fr)]">
      <SkipLink />
      <Sidebar groups={groups} showSettings={showSettings} onFind={toggleFinding} />
      <div className="flex min-w-0 flex-1 flex-col">
        {!training && <MobileHeader unread={unread} onFind={toggleFinding} />}
        <div
          ref={setTopBar}
          className="sticky top-0 z-30 hidden border-b border-line bg-page lg:block lg:empty:hidden"
        />
        <main
          id="content"
          tabIndex={-1}
          className={cn(
            'mx-auto w-full max-w-6xl flex-1 px-4 pb-28 pt-6 outline-none sm:px-6 lg:mx-0 lg:max-w-[1280px] lg:px-8 lg:pb-12 lg:pt-5',
            training && 'flex flex-col',
          )}
        >
          <TopBarProvider value={topBar}>
            {banner}
            {children}
          </TopBarProvider>
        </main>
        {mayTrain && tabs.includes('workouts') && <RunningElsewhere />}
      </div>
      {!training && <MobileTabBar tabs={tabs} />}
      {finding && (
        <CommandPalette
          groups={groups}
          showSettings={showSettings}
          onClose={() => setFinding(false)}
        />
      )}
    </div>
  );
}

export function AppShell() {
  const { prefs, loading, error, refetch } = usePreferences();
  const { activeClient, setActiveClient } = useAuth();
  const notifications = useCoachNotifications();
  const coach = useCoachProfile();
  const location = useLocation();
  const navigate = useNavigate();
  const clientMode = activeClient !== null;
  const tabs = shownTabs(prefs, clientMode);
  const hidden = isHiddenPath(location.pathname, tabs, clientMode);
  const unread = notifications.data?.unread_count ?? 0;
  useEffect(() => {
    if (!loading && !error && hidden) navigate('/', { replace: true });
  }, [error, hidden, loading, navigate]);
  if (loading) return <PageLoader label={t('Loading your settings…')} />;
  if (error)
    return (
      <OpeningError
        error={error}
        onRetry={() => void refetch()}
        onLeaveClient={clientMode ? () => setActiveClient(null) : undefined}
      />
    );
  if (hidden) return <PageLoader label={t('Opening Today…')} />;
  if (location.pathname === SETUP_PATH)
    return (
      <LiveProvider>
        <Outlet />
      </LiveProvider>
    );
  const coachMode = coach.data?.coach_mode ?? false;
  return (
    <LiveProvider>
      <ShellFrame
        tabs={tabs}
        groups={navGroups({ tabs, clientMode, coachMode, unread, hosted: hostedWeb.pages })}
        showSettings={!clientMode}
        unread={unread}
        banner={activeClient ? <ActiveClientBanner client={activeClient} /> : null}
      >
        <Outlet />
      </ShellFrame>
    </LiveProvider>
  );
}
