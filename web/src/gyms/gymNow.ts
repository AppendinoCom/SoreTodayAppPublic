import type { Gym, GymNow } from '../api/types';
import { equipmentWord } from '../catalog/shownWords';
import { gymNameOf } from './equipmentNames';
import type { GymChoice } from './useGyms';
import { inSentence, t } from '../text/text';

/** What is said about a gym chosen for today only; null on an ordinary day. */
export function onlyTodayText(now: GymNow, gyms: readonly Gym[]): string | null {
  if (!now.only_today) return null;
  const usual = gyms.find(({ id }) => id === now.usual_gym_id);
  const name = gymNameOf(now);
  const today =
    name === null ? t('Today you train without a gym.') : t('Today you train at {name}.', { name });
  const tomorrow = usual
    ? t('Tomorrow it is {name} again.', { name: usual.name })
    : t('Tomorrow it is no gym again.');
  return `${today} ${tomorrow}`;
}

/** The gym as it is named where it can be changed: "City Gym", "Hotel gym · today", "No gym". */
export function gymNowName(now: GymNow): string {
  const name = gymNameOf(now) ?? t('No gym');
  return now.only_today ? t('{name} · today', { name }) : name;
}

/** "City Gym has no bench, squat rack." for an exercise that cannot be done there. */
export const lacksText = (gym: string, equipment: readonly string[]): string =>
  t('{gym} has no {equipment}.', {
    gym,
    equipment: equipment.map((word) => inSentence(equipmentWord(word))).join(', '),
  });

export interface GymOption {
  label: string;
  choice: GymChoice;
  /** The one trained at now. */
  here: boolean;
}

/** Where the lifter can say they train today: their gyms, none, or a ready-made one when away. */
export function todayOptions(
  now: GymNow,
  gyms: readonly Gym[],
  travel: readonly { id: string; name: string }[],
): { own: GymOption[]; away: GymOption[] } {
  const here = (id: string | null) => now.travel === null && (now.gym?.id ?? null) === id;
  return {
    own: [
      ...gyms.map(({ id, name }) => ({
        label: id === now.usual_gym_id ? t('{name} (usual)', { name }) : name,
        choice: { gym_id: id, only_today: true },
        here: here(id),
      })),
      { label: t('No gym'), choice: { gym_id: null, only_today: true }, here: here(null) },
    ],
    away: travel.map(({ id, name }) => ({
      label: name,
      choice: { travel: id },
      here: now.travel === id,
    })),
  };
}
