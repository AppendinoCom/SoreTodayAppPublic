import { t, tc } from '../text/text';
import type { ActivityId } from './types';

const NAMES: Record<ActivityId, string> = {
  run: t('Run outside'),
  treadmill: t('Treadmill'),
  rowing: t('Rowing machine'),
  bike: t('Stationary bike'),
  'air-bike': t('Air bike'),
  elliptical: t('Elliptical'),
  stairs: t('Stair climber'),
  'ski-erg': t('Ski erg'),
  'jump-rope': t('Jump rope'),
  walk: tc('activity', 'Walk'),
  swim: tc('activity', 'Swim'),
  cycle: t('Ride outside'),
  hike: tc('activity', 'Hike'),
  other: t('Other activity'),
};

/**
 * An activity of the API's catalogue in the language of the page; one this web does not know yet
 * by the API's name, which is English.
 */
export const activityName = ({ id, name }: { id: string; name: string }): string =>
  (NAMES as Record<string, string | undefined>)[id] ?? name;
