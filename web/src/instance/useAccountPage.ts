import { hostedWeb } from '../hosted';
import type { AccountPage } from '../hosting/hosted-web';
import { useCapabilities } from './useInstance';

/** The page that says what the account has; null on a server where every account has everything. */
export function useAccountPage(): AccountPage | null {
  return useCapabilities().data?.mode === 'managed' ? hostedWeb.accountPage : null;
}
