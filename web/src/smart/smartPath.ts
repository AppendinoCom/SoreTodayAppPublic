import { t } from '../text/text';

/** Where a Smart workout is put together, and what its address says about it. */

export const SMART_PATH = '/workouts/smart';
/** The cardio of today: the session suggested for it, or any activity freely. */
export const CARDIO_PATH = '/workouts/cardio';

/** What the API calls a workout for each day of a split, whatever the language of the page. */
export const FOCUS_NAME = {
  fullBody: 'Full body',
  upper: 'Upper',
  lower: 'Lower',
  push: 'Push',
  pull: 'Pull',
  legs: 'Legs',
} as const;

/** The days of a split a workout can be for, in the app's order and words. */
export const FOCUS_LABEL = {
  fullBody: t('Full body'),
  upper: t('Upper'),
  lower: t('Lower'),
  push: t('Push'),
  pull: t('Pull'),
  legs: t('Legs'),
} as const;
export type SmartFocus = keyof typeof FOCUS_LABEL;

export const isFocus = (value: unknown): value is SmartFocus =>
  typeof value === 'string' && Object.hasOwn(FOCUS_LABEL, value);

/** A Smart workout of the weekly plan: what it is for, how long, and the item itself. */
export interface PlannedSmart {
  focus: SmartFocus | null;
  minutes: number | null;
  sessionId: string;
}

/** The page of the Smart workout, set as the plan has it. */
export function smartPath({ focus, minutes, sessionId }: PlannedSmart): string {
  const params = new URLSearchParams();
  if (focus !== null) params.set('focus', focus);
  if (minutes !== null) params.set('minutes', String(minutes));
  params.set('item', sessionId);
  return `${SMART_PATH}?${params}`;
}
