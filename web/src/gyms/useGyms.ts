import { useMutation, useQuery, useQueryClient, type QueryClient } from '@tanstack/react-query';
import { useMemo } from 'react';
import type { EquipmentCatalogue, ExercisesOutOfReach, Gym, GymNow } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { useNotice } from '../ui/Notice';
import type { GymInput } from './equipment';
import { gymNameOf, shownCatalogue } from './equipmentNames';

export const gymsKey = ['gyms'] as const;

/** The lifter's gyms, in their order. */
export function useGyms() {
  const { api } = useAuth();
  return useQuery({
    queryKey: [...gymsKey, 'list'],
    queryFn: () => api.get<{ gyms: Gym[] }>('/v1/gyms'),
  });
}

/** The gym trained at now: the usual one, or the one chosen for today. */
export function useGymNow(enabled = true) {
  const { api } = useAuth();
  return useQuery({
    queryKey: [...gymsKey, 'now'],
    queryFn: () => api.get<GymNow>('/v1/gyms/active'),
    enabled,
  });
}

/** What the gym trained at lacks for which exercises. */
function useOutOfReach() {
  const { api } = useAuth();
  return useQuery({
    queryKey: [...gymsKey, 'out-of-reach'],
    queryFn: () => api.get<ExercisesOutOfReach>('/v1/gyms/active/out-of-reach'),
  });
}

/** The gym trained at now, with what it lacks for each exercise that cannot be done there. */
export interface GymReach {
  gym: string;
  lacks: ReadonlyMap<string, readonly string[]>;
}

/** Null when no gym is chosen, or while it is not known. */
export function useGymReach(): GymReach | null {
  const now = useGymNow().data;
  const gym = now ? gymNameOf(now) : null;
  const outside = useOutOfReach().data?.exercises;
  return useMemo(
    () =>
      gym === null || outside === undefined
        ? null
        : { gym, lacks: new Map(outside.map((each) => [each.exercise_id, each.equipment])) },
    [gym, outside],
  );
}

/**
 * Every piece of equipment, the ready-made gyms and the usual weights, named in the language of the
 * page; the same for everybody.
 */
export function useEquipment() {
  const { api } = useAuth();
  return useQuery({
    queryKey: ['equipment'],
    queryFn: () => api.get<EquipmentCatalogue>('/v1/gyms/equipment'),
    select: shownCatalogue,
    staleTime: Infinity,
  });
}

/**
 * What a gym decides, read again once a gym changed: the weights suggested in a workout with its
 * bands, the swaps offered, the program day made fit for it, what planned percentages come to and
 * the settings that name the gym. A Smart workout and cardio are asked for by the gym itself.
 */
const FOLLOWS_GYM = [
  gymsKey,
  ...[['settings'], ['live-workout'], ['alternatives'], ['adapted-day'], ['sync-overview']],
  ...[['plan-today'], ['routines'], ['routine'], ['program']],
];

export const gymsChanged = (client: QueryClient): Promise<unknown> =>
  Promise.all(FOLLOWS_GYM.map((queryKey) => client.invalidateQueries({ queryKey })));

/** A gym of the lifter's or none, or a ready-made one for a day away. */
export type GymChoice = { gym_id: string | null; only_today?: boolean } | { travel: string };

const path = (id: string): string => `/v1/gyms/${encodeURIComponent(id)}`;

/** Everything that can be done to the gyms; what follows from a gym is read again after each. */
export function useGymWrites() {
  const { api } = useAuth();
  const client = useQueryClient();
  const notice = useNotice();
  const settle = {
    onSuccess: () => gymsChanged(client),
    onError: (error: Error) => notice.error(error),
  };
  return {
    save: useMutation({
      mutationFn: ({ id, input }: { id: string | null; input: GymInput }) =>
        id === null ? api.post<Gym>('/v1/gyms', input) : api.patch<Gym>(path(id), input),
      ...settle,
    }),
    duplicate: useMutation({
      mutationFn: (id: string) => api.post<Gym>(`${path(id)}/duplicate`),
      ...settle,
    }),
    remove: useMutation({ mutationFn: (id: string) => api.delete(path(id)), ...settle }),
    choose: useMutation({
      mutationFn: (choice: GymChoice) => api.put<GymNow>('/v1/gyms/active', choice),
      onSuccess: (now) => {
        client.setQueryData([...gymsKey, 'now'], now);
        return gymsChanged(client);
      },
      onError: settle.onError,
    }),
  };
}
