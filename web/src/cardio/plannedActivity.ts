import type { PlannedSessionDocument } from '../api/types';
import type { CardioActivity, CardioCatalogue } from './types';
import { t } from '../text/text';

/** What can be planned besides a cardio activity, and what it is called without a name. */
export const OTHER_NAME = {
  strength: t('Strength session'),
  sport: t('Sport'),
  hardDay: t('Other hard day'),
  rest: t('Rest day'),
} as const;

const samePlan = (activity: CardioActivity, planned: { type: string; modality?: unknown }) =>
  activity.planned_as.type === planned.type && activity.planned_as.modality === planned.modality;

/** The catalogue's activity an item is planned on; undefined for lifting, rest and a sport. */
export function plannedActivityOf(
  { activity, cardio }: PlannedSessionDocument,
  catalogue: CardioCatalogue,
): CardioActivity | undefined {
  // `other` is a sport of the lifter's own, picked and named as such.
  const known = catalogue.activities.filter(({ id }) => id !== 'other');
  const byId = (id: unknown) => known.find((a) => a.id === id);
  if (!activity) return byId(cardio?.modality);
  return byId(activity.modality) ?? known.find((a) => samePlan(a, { ...activity }));
}
