import type { CardioModality, CardioOverTime } from '../../../api/types';

const NO_ZONES = [0, 0, 0, 0, 0];

/** The activity the address asks for (`?activity=run`), when it was done in the period. */
export const pickedActivity = (
  { modalities }: Pick<CardioOverTime, 'modalities'>,
  asked: string | null,
): CardioModality | null => modalities.find(({ modality }) => modality === asked) ?? null;

/** The same period as if only this activity were done in it. */
export function onlyActivity(data: CardioOverTime, activity: CardioModality): CardioOverTime {
  const { seconds, meters, sessions, zone_seconds, before, on_target } = activity;
  return {
    ...data,
    now: { seconds, meters, sessions, zone_seconds },
    before: before && { ...before, zone_seconds: NO_ZONES },
    on_target,
    modalities: [activity],
    series: data.series.map(({ from, to, modalities }) => {
      const own = modalities.filter(({ modality }) => modality === activity.modality);
      const sum = own[0] ?? { seconds: 0, meters: 0, sessions: 0, zone_seconds: NO_ZONES };
      return {
        from,
        to,
        seconds: sum.seconds,
        meters: sum.meters,
        sessions: sum.sessions,
        zone_seconds: sum.zone_seconds,
        modalities: own,
      };
    }),
  };
}
