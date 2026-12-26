import type { Tonight, WellnessDay } from '../api/types';
import { formatMinutes } from '../lib/format';
import { sleepMinutesOf } from './wellnessMath';
import { t } from '../text/text';

/** A night on the day, measured or typed; before the first one the app shows no Tonight card. */
export const hasNight = (day: WellnessDay): boolean =>
  sleepMinutesOf(day) !== null || Boolean(day.check_in?.bedtime && day.check_in.wakeTime);

/** The words of the Tonight card, as in the app (`TonightCard` in day_cards.dart). */
export function tonightText(tonight: Tonight): { title: string; detail: string } {
  const { bedtime, needed_minutes: needed, debt_minutes: debt } = tonight;
  const duration = formatMinutes(needed);
  const owed =
    debt > 0 ? t('debt {duration}', { duration: formatMinutes(debt) }) : t('no sleep debt');
  return bedtime === null
    ? { title: t('{duration} of sleep', { duration }), detail: owed }
    : {
        title: t('In bed by {bedtime}', { bedtime }),
        detail: `${t('for {duration} of sleep', { duration })} · ${owed}`,
      };
}
