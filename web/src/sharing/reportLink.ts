import { t } from '../text/text';

/** Where people write to us; the app has the same address (`app/lib/domain/site_links.dart`). */
export const CONTACT_EMAIL = 'contact@soretoday.app';

/** An e-mail that reports the shared plan at `pageUrl`. */
export function reportLinkOf(pageUrl: string): string {
  const subject = encodeURIComponent(t('Report a shared plan'));
  const body = encodeURIComponent(`${pageUrl}\n\n${t('What is wrong with it:')} `);
  return `mailto:${CONTACT_EMAIL}?subject=${subject}&body=${body}`;
}
