import { t } from '../text/text';

/**
 * What a capability the server withholds means (ADR 0002), in one plain sentence. Never a price or
 * a reason: the server decides, the web only says what does not work for this account.
 */
const WITHHELD: Record<string, string> = {
  sync: t('This account does not sync to this server, so its data is not here.'),
  api: t(
    'This account may not use the API on this server, so API keys and connected assistants do not work for it.',
  ),
  coach: t('This account may not manage clients on this server.'),
  publish: t('This account may not publish on this server.'),
};

export function withheldText(capability: string | null | undefined): string {
  return (capability && WITHHELD[capability]) ?? t('This account may not use this on this server.');
}
