import type { CardioModality, CardioOverTime } from '../../../api/types';
import { SERIES_COLORS } from '../../../ui/charts/ChartParts';
import { t } from '../../../text/text';

type Modalities = Pick<CardioOverTime, 'modalities'>['modalities'];

/** How many activities get a part of their own. */
const roomFor = (modalities: Modalities) =>
  modalities.length > SERIES_COLORS.length ? SERIES_COLORS.length - 1 : 4;

/** The colour of each activity, so that it keeps it when only one of them is shown. */
export function activityColors(modalities: Modalities): ReadonlyMap<string, string> {
  const room = roomFor(modalities);
  return new Map(
    modalities.map(({ modality }, index) => [
      modality,
      SERIES_COLORS[Math.min(index, room)] ?? 'var(--ac)',
    ]),
  );
}

/**
 * The activities as the parts of a column: the ones with most time get a colour of their own, the
 * rest are one part together, since a chart never needs more colours than it has.
 */
export function activitySeries(
  { modalities }: Pick<CardioOverTime, 'modalities'>,
  colors = activityColors(modalities),
) {
  const own = modalities.slice(0, roomFor(modalities));
  const hasOther = modalities.length > own.length;
  type Part = CardioOverTime['series'][number]['modalities'][number];
  return {
    series: [
      ...own.map(({ name, modality }) => ({ name, color: colors.get(modality) ?? 'var(--ac)' })),
      ...(hasOther ? [{ name: t('Other'), color: SERIES_COLORS[own.length] ?? 'var(--ac)' }] : []),
    ],
    /** One value for each part, of what a week's activities did. */
    valuesOf: (parts: readonly Part[], measure: 'seconds' | 'meters'): number[] => {
      const amounts = own.map(
        ({ modality }) => parts.find((part) => part.modality === modality)?.[measure] ?? 0,
      );
      if (!hasOther) return amounts;
      const known = new Set(own.map(({ modality }) => modality));
      const rest = parts
        .filter((part) => !known.has(part.modality))
        .reduce((sum, part) => sum + part[measure], 0);
      return [...amounts, rest];
    },
  };
}

/** Why there is no time in zones: a watch measures it, an average typed in later has none. */
export const withoutZones = (modalities: readonly Pick<CardioModality, 'heart_rate'>[]): string =>
  modalities.some((activity) => activity.heart_rate !== null)
    ? t('These sessions have only an average heart rate, not the time in each zone.')
    : t(
        'No heart rate was measured in this period. A watch or a chest strap does it while you train with the phone.',
      );
