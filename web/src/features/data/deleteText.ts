import type { AccountDeletion } from '../../api/types';
import { CONTACT_EMAIL } from '../../sharing/reportLink';
import { t } from '../../text/text';

const NOTHING = t('Nothing stored');

/** What deleting the history takes: `1,248 workouts and 29,016 sets stored`. */
export const storedHistoryText = (workouts: number, sets: number): string =>
  workouts === 0
    ? NOTHING
    : t(
        '{workouts, plural, one{{workouts} workout} other{{workouts} workouts}} and {sets, plural, one{{sets} set} other{{sets} sets}} stored',
        { workouts, sets },
      );

/** What deleting wellness takes, as the app says it: `90 days and 30 check-ins stored`. */
export function storedWellnessText(days: number, checkIns: number): string {
  if (days > 0 && checkIns > 0)
    return t(
      '{days, plural, one{{days} day} other{{days} days}} and {checkIns, plural, one{{checkIns} check-in} other{{checkIns} check-ins}} stored',
      { days, checkIns },
    );
  if (days > 0)
    return t('{days, plural, one{{days} day stored} other{{days} days stored}}', { days });
  if (checkIns > 0)
    return t(
      '{checkIns, plural, one{{checkIns} check-in stored} other{{checkIns} check-ins stored}}',
      { checkIns },
    );
  return NOTHING;
}

/** How deleting the account went; the sign-in stays where the server could not delete it. */
export const accountDeletedText = (deletion: AccountDeletion): string =>
  deletion.auth_user === 'deleted'
    ? t('Account deleted')
    : t(
        'Everything in your account is deleted. The sign-in with your e-mail address could not be deleted: write to {email} and we delete it.',
        { email: CONTACT_EMAIL },
      );
