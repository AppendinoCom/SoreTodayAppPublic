import { Info, Smartphone } from 'lucide-react';
import type { WellnessDay } from '../api/types';
import { NoticeLine } from '../ui/NoticeLine';
import { fromDayLine, isCheckInPending } from './snapshot';
import { t } from '../text/text';

/** The app's one line of advice for the day, or another wording of it. */
export function AdviceLine({ line }: { line: string | null }) {
  return line === null ? null : <NoticeLine icon={Info}>{line}</NoticeLine>;
}

/** Which day the numbers are from, when the phone has not sent today's. */
export function FromDayLine({ shown, today }: { shown: string; today: string }) {
  const line = fromDayLine(shown, today);
  return line === null ? null : <NoticeLine icon={Smartphone}>{line}</NoticeLine>;
}

/** Why the scores of a day are missing or older than what the lifter just answered. */
export function PendingLine({ day }: { day: WellnessDay }) {
  if (isCheckInPending(day)) {
    return (
      <NoticeLine icon={Smartphone}>
        {day.scores?.readiness == null
          ? t('Your phone works out Readiness from this check-in the next time you open the app.')
          : t(
              'Readiness does not count this check-in yet. Your phone does it the next time you open the app.',
            )}
      </NoticeLine>
    );
  }
  if (day.scores !== null) return null;
  return (
    <NoticeLine icon={Smartphone}>
      {t('Your phone works out the scores. Open the app and let it sync, and they show here.')}
    </NoticeLine>
  );
}
