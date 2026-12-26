import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { useCallback, useMemo, useRef, useState } from 'react';
import { useSearchParams } from 'react-router-dom';
import type { SmartChange, SmartPlan, SmartProposal, SmartWorkout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useGymNow } from '../../gyms/useGyms';
import { todayString } from '../../lib/format';
import { useNotice } from '../../ui/Notice';
import { askedParams, readAsked, wishOf, type Asked } from './smartWish';

/** What is asked for, kept in the address of the page. */
export function useAsked() {
  const [params, setParams] = useSearchParams();
  const asked = useMemo(() => readAsked(params), [params]);
  const ask = useCallback(
    (change: Partial<Asked>) =>
      setParams((now) => askedParams({ ...readAsked(now), ...change }), { replace: true }),
    [setParams],
  );
  return { asked, ask };
}

/** The workout the API puts together for what is asked, at the gym trained at now. */
export function useProposal(asked: Asked) {
  const { api } = useAuth();
  const gym = useGymNow();
  const wish = wishOf(asked, todayString());
  const key = JSON.stringify([wish, gym.data?.gym?.id ?? null]);
  return useQuery({
    queryKey: ['smart-workout', key],
    // The key goes with the answer: while the next one is on its way the last is still shown.
    queryFn: async () => ({
      ...{ key, proposal: await api.post<SmartProposal>('/v1/smart-workout', wish) },
    }),
    enabled: !gym.isPending,
    placeholderData: keepPreviousData,
    // The workout must not change under the lifter's hands; the page asks anew when it is opened.
    staleTime: Infinity,
    gcTime: 0,
  });
}

/** What to change, said of the workout as it is once the changes before it are done. */
export type ChangeOf = (now: SmartWorkout) => SmartChange | null;

/** The workout with what the lifter changed in it; another proposal starts it over. */
export function useChanges(proposed: SmartWorkout | null, key: string) {
  const { api } = useAuth();
  const notice = useNotice();
  const [edited, setEdited] = useState<{ key: string; workout: SmartWorkout } | null>(null);
  // Nothing is proposed while a workout is going on, whatever was changed before it began.
  const workout = proposed && edited?.key === key ? edited.workout : proposed;
  const last = useRef<{ key: string; work: Promise<SmartWorkout | null> } | null>(null);
  /** Runs after the changes sent before it, so quick clicks never lose one another. */
  const change = useCallback(
    (changeOf: ChangeOf): Promise<SmartWorkout | null> => {
      const before = last.current?.key === key ? last.current.work : Promise.resolve(proposed);
      const work = before.then(async (now) => {
        const change = now && changeOf(now);
        if (!now || !change) return now;
        try {
          const next = await api.post<SmartWorkout>('/v1/smart-workout/changes', {
            ...{ plan: now.plan, change },
          });
          setEdited({ key, workout: next });
          return next;
        } catch (error) {
          notice.error(error);
          return now;
        }
      });
      last.current = { key, work };
      return work;
    },
    [api, key, notice, proposed],
  );
  const putBack = useCallback(
    (before: SmartWorkout) => {
      last.current = { key, work: Promise.resolve(before) };
      setEdited({ key, workout: before });
    },
    [key],
  );
  return { workout, change, putBack };
}

export type SmartChanges = ReturnType<typeof useChanges>;

/** The plan to start: with every change that is still on its way. */
export const planOf = async (changes: SmartChanges): Promise<SmartPlan | null> =>
  (await changes.change(() => null))?.plan ?? null;
