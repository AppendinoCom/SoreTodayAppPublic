import { useQuery, useQueryClient } from '@tanstack/react-query';
import type { AccountCapabilities, Capability, CapabilityName, Instance } from '../api/types';
import { useAuth } from '../auth/AuthProvider';
import { config } from '../config';

/** `GET /v1/instance`: who this server is. Public, so it is read without a token. */
export function useInstance() {
  return useQuery({
    queryKey: ['instance'],
    staleTime: 5 * 60_000,
    queryFn: async (): Promise<Instance> => {
      const response = await fetch(`${config.apiBaseUrl}/v1/instance`, {
        headers: { Accept: 'application/json' },
      });
      if (!response.ok) throw new Error(`The server answered ${response.status}`);
      return (await response.json()) as Instance;
    },
  });
}

export const CAPABILITIES_KEY = ['account-capabilities'];

/** What the signed-in account may do here, as the server says; the web never works it out. */
export function useCapabilities() {
  const { api } = useAuth();
  return useQuery({
    queryKey: CAPABILITIES_KEY,
    staleTime: 5 * 60_000,
    // Never a client's: a coach who acts for one still asks about their own account.
    queryFn: () => api.own().get<AccountCapabilities>('/v1/account/capabilities'),
  });
}

export const capabilityOf = (
  capabilities: AccountCapabilities | undefined,
  name: CapabilityName,
): Capability | undefined => capabilities?.capabilities.find((entry) => entry.name === name);

/**
 * Whether the server says the account lacks [name]. False while the answer is loading or failed:
 * a feature is only marked off when the server said so.
 */
export function isWithheld(capabilities: AccountCapabilities | undefined, name: CapabilityName) {
  return capabilityOf(capabilities, name)?.granted === false;
}

/** Reads again what the account may do: using something may have changed it. */
export function useCapabilitiesRefresh(): () => Promise<void> {
  const queryClient = useQueryClient();
  return () => queryClient.invalidateQueries({ queryKey: CAPABILITIES_KEY });
}
