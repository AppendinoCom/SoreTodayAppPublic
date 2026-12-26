import { useQueryClient } from '@tanstack/react-query';
import { useEffect, useMemo, type ReactNode } from 'react';
import type { SheetChange } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { newId } from '../editor/model';
import { usePreferences } from '../prefs/PreferencesProvider';
import { errorMessage, useNotice } from '../ui/Notice';
import { PartClocks } from './cardio/partClocks';
import { LiveContext, type LiveContextValue } from './liveContext';
import { liveKey, LiveStores, RUNNING_KEY } from './liveStores';
import { RestSound } from './rest/restSound';
import { RestClock } from './rest/restTimer';
import { useTimerBeep } from './rest/timerSound';
import { StartProvider } from './start/StartProvider';
import { t } from '../text/text';

const WHAT: Partial<Record<SheetChange['kind'], string>> = {
  log_set: t('A set was not saved'),
  add_exercise: t('The exercise was not added'),
  remove_set: t('The set was not removed'),
};

const CLOCKS = 'soretoday.cardio.';

const tabId = (): string => {
  const known = sessionStorage.getItem('soretoday.tab');
  if (known) return known;
  const made = newId();
  sessionStorage.setItem('soretoday.tab', made);
  return made;
};

function useLiveContext(owner: string): LiveContextValue {
  const { api } = useAuth();
  const queryClient = useQueryClient();
  const notice = useNotice();
  const value = useMemo((): LiveContextValue => {
    const stores = new LiveStores({
      ...{ owner, api, queryClient, storage: localStorage },
      onRefused: (change, error) =>
        notice.show(
          `${WHAT[change.kind] ?? t('A change was not saved')}: ${errorMessage(error)}`,
          'error',
        ),
      onGone: (workoutId) => {
        void queryClient.invalidateQueries({ queryKey: liveKey(workoutId) });
        void queryClient.invalidateQueries({ queryKey: RUNNING_KEY });
      },
    });
    const rest = new RestClock({
      ...{ storage: localStorage, key: `soretoday.rest.${owner}`, tab: tabId(), now: Date.now },
      onTaken: (workoutId, origin, seconds) =>
        stores.of(workoutId).outbox.push({
          kind: 'rest_taken',
          ...origin,
          type: origin.type as Extract<SheetChange, { kind: 'rest_taken' }>['type'],
          seconds,
        }),
    });
    const clocks = new PartClocks({
      ...{ storage: localStorage, key: `${CLOCKS}${owner}`, now: Date.now },
    });
    return { stores, rest, clocks, sound: new RestSound() };
  }, [api, notice, owner, queryClient]);
  useEffect(() => value.stores.watch(), [value]);
  useEffect(() => {
    const elsewhere = ({ key }: StorageEvent) => key?.startsWith(CLOCKS) && value.clocks.reload();
    window.addEventListener('storage', elsewhere);
    return () => window.removeEventListener('storage', elsewhere);
  }, [value]);
  return value;
}

/** Ends the rest on time wherever the lifter is on the web, and sounds it. */
function useRestRunning({ rest, sound }: LiveContextValue): void {
  const { timerBeep: setting, timerEnabled } = usePreferences().prefs;
  const timerBeep = useTimerBeep(setting);
  useEffect(() => {
    let end: ReturnType<typeof setTimeout> | undefined;
    const follow = () => {
      clearTimeout(end);
      const timer = rest.timer();
      sound.follow(timer, timerBeep, Date.now());
      if (timer) end = setTimeout(() => rest.expire() || follow(), timer.endsAt - Date.now());
    };
    const elsewhere = ({ key }: StorageEvent) =>
      key?.startsWith('soretoday.rest.') && rest.reload();
    // After a reload the page may sound only once it was pressed.
    const pressed = () => {
      sound.unlock();
      follow();
    };
    if (!timerEnabled) rest.skip();
    follow();
    const leave = rest.subscribe(follow);
    window.addEventListener('storage', elsewhere);
    window.addEventListener('pointerdown', pressed, { once: true, capture: true });
    window.addEventListener('keydown', pressed, { once: true, capture: true });
    return () => {
      clearTimeout(end);
      leave();
      sound.follow(null, 'off', 0);
      window.removeEventListener('storage', elsewhere);
      window.removeEventListener('pointerdown', pressed, { capture: true });
      window.removeEventListener('keydown', pressed, { capture: true });
    };
  }, [rest, sound, timerBeep, timerEnabled]);
}

function OwnLive({ owner, children }: { owner: string; children: ReactNode }) {
  const value = useLiveContext(owner);
  useRestRunning(value);
  return (
    <LiveContext.Provider value={value}>
      <StartProvider>{children}</StartProvider>
    </LiveContext.Provider>
  );
}

/** Around the pages of the portal. While a coach acts for a client nothing is trained here. */
export function LiveProvider({ children }: { children: ReactNode }) {
  const { user, activeClient } = useAuth();
  if (!user || activeClient !== null) return <>{children}</>;
  return (
    <OwnLive key={user.id} owner={user.id}>
      {children}
    </OwnLive>
  );
}
