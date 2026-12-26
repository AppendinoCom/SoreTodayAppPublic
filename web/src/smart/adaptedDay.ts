import { useQuery } from '@tanstack/react-query';
import type { ApiClient } from '../api/client';
import type { AdaptedDay } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { lacksText } from '../gyms/gymNow';
import { t } from '../text/text';

/** The program day the gym cannot do as planned: what stands in, for one workout. */

export interface ProgramDayAt {
  week: number;
  dayId: string;
}

export interface SlotStandIn {
  slot_id: string;
  exercise_id: string;
}

/** The day made fit for the gym trained at now; the one up next when none is given. */
export async function adaptedDay(api: ApiClient, at?: ProgramDayAt): Promise<AdaptedDay | null> {
  const { offer } = await api.get<{ offer: AdaptedDay | null }>('/v1/smart-workout/program-day', {
    ...(at && { week_number: at.week, day_id: at.dayId }),
  });
  return offer;
}

/** The offer for a day; null while unknown, without one, and for no day. */
export function useAdaptedDay(at: ProgramDayAt | null): AdaptedDay | null {
  const { api } = useAuth();
  const { data } = useQuery({
    queryKey: ['adapted-day', at?.week, at?.dayId],
    queryFn: () => adaptedDay(api, at ?? undefined),
    enabled: at !== null,
    // Only an offer: the day starts without it too.
    retry: false,
  });
  return data ?? null;
}

/** The swaps that found a stand-in. */
export const standInsOf = ({ swaps }: AdaptedDay): SlotStandIn[] =>
  swaps.flatMap(({ slot_id, to }) =>
    to === null ? [] : [{ slot_id, exercise_id: to.exercise_id }],
  );

/** What the offer is: "The same muscles and sets, 2 exercises swapped for what Hotel has." */
export function adaptedText(day: AdaptedDay): string {
  const count = standInsOf(day).length;
  const gym = day.gym?.name ?? t('the gym');
  if (!day.is_paused)
    return count === 0
      ? t('The same muscles and sets.')
      : t(
          'The same muscles and sets, {count, plural, one{{count} exercise} other{{count} exercises}} swapped for what {gym} has.',
          { count, gym },
        );
  return count === 0
    ? t('Your program is not running, so the day is trained as a workout of its own.')
    : t(
        'Your program is not running, so the day is trained as a workout of its own, with {count, plural, one{{count} exercise} other{{count} exercises}} swapped for what {gym} has.',
        { count, gym },
      );
}

/** Why an exercise is swapped: "Hotel has no barbell." */
export const swapReason = ({ gym }: AdaptedDay, { missing }: AdaptedDay['swaps'][number]): string =>
  lacksText(gym?.name ?? t('The gym'), missing);
