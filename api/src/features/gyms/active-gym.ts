import { readLifterCalendar } from '../../db/lifter-calendar.js';
import type { UserTransaction } from '../../db/user-scope.js';
import { localDay } from '../../engine/calendar/lifter-calendar.js';
import { presetItems } from '../../engine/library/gym-items.js';
import type { GymsRepository } from './gyms.repository.js';

/** Where the lifter trains now, with what is there. */
export interface ActiveGym {
  id: string;
  name: string;
  equipment: readonly string[];
  /** What it says about its weights and bands; null when nothing. */
  weights: unknown;
}

/** The gym trained at now, and how it was chosen. */
export interface GymNow {
  gym: ActiveGym | null;
  /** The usual gym, when it is one of the lifter's. */
  usualId: string | null;
  /** Chosen for today only. */
  forToday: boolean;
  /** The ready-made gym of a day away. */
  travel: string | null;
}

/** The settings of the app that say where the lifter trains. */
export const GYM_SETTINGS = { usual: 'activeGym', today: 'gymForToday' } as const;

const textOf = (value: unknown): string | null => (typeof value === 'string' ? value : null);

/** The choice for today only (the app's `GymForToday`), when it is still for today. */
function choiceOf(value: unknown, today: string) {
  if (typeof value !== 'object' || value === null) return null;
  const choice = value as Record<string, unknown>;
  if (choice['day'] !== today) return null;
  const preset = textOf(choice['travel']);
  const equipment = preset === null ? undefined : presetItems(preset);
  if (preset === null || equipment === undefined)
    return { gymId: textOf(choice['gym']), travel: null };
  const name = textOf(choice['name']) ?? preset;
  return {
    gymId: null,
    travel: { preset, gym: { id: `travel-${preset}`, name, equipment, weights: null } },
  };
}

/** The lifter's day, by which a choice for today only is kept and forgotten. */
export const lifterDay = async (trx: UserTransaction, now: () => Date): Promise<string> =>
  localDay(now(), await readLifterCalendar(trx));

/**
 * Where the lifter trains now (the app's `activeGymProvider`): the gym chosen for today, one of
 * theirs or a ready-made one for the road, else their usual one; none without a gym.
 */
export function createGymNow(repository: GymsRepository, now: () => Date) {
  return async (trx: UserTransaction): Promise<GymNow> => {
    const settings = await repository.settings(trx, Object.values(GYM_SETTINGS));
    const valueOf = (key: string): unknown => settings.get(key)?.data.value;
    const choice = choiceOf(valueOf(GYM_SETTINGS.today), await lifterDay(trx, now));
    const gyms = await repository.list(trx);
    const byId = (id: string | null) => gyms.find((gym) => gym.id === id);
    const usual = byId(textOf(valueOf(GYM_SETTINGS.usual)));
    const usualId = usual?.id ?? null;
    if (choice?.travel != null)
      return { gym: choice.travel.gym, usualId, forToday: true, travel: choice.travel.preset };
    const today = byId(choice?.gymId ?? null);
    const gym = today ?? usual;
    return {
      gym: gym === undefined ? null : { id: gym.id, ...gym.data },
      usualId,
      forToday: today !== undefined,
      travel: null,
    };
  };
}

/** Only the gym of {@link createGymNow}: what loads and swaps are chosen by. */
export function createActiveGym(repository: GymsRepository, now: () => Date) {
  const gymNow = createGymNow(repository, now);
  return async (trx: UserTransaction): Promise<ActiveGym | null> => (await gymNow(trx)).gym;
}
