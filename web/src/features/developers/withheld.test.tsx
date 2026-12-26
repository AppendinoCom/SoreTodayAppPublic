import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';
import type { AccountCapabilities } from '../../api/types';
import { withheldText } from '../../instance/capabilityText';
import type * as InstanceHooks from '../../instance/useInstance';
import { ApiKeysCard } from './ApiKeysCard';

const capabilities: AccountCapabilities = {
  mode: 'open',
  capabilities: (['sync', 'api', 'coach', 'publish'] as const).map((name) => ({
    name,
    granted: name === 'coach' || name === 'publish',
    source: name === 'coach' || name === 'publish' ? 'instance' : null,
    until: null,
  })),
};

vi.mock('../../instance/useInstance', async (actual) => ({
  ...(await actual<typeof InstanceHooks>()),
  useCapabilities: () => ({ data: capabilities }),
}));
vi.mock('../../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));
vi.mock('./useApiKeyManager', () => ({
  useApiKeyManager: () => ({
    name: '',
    scope: 'read',
    create: { isPending: false, mutate: () => undefined },
    revoke: { isPending: false, mutate: () => undefined },
    query: { isPending: false, isError: false, data: { api_keys: [] } },
    created: null,
    revoking: null,
    setName: () => undefined,
    setScope: () => undefined,
    setCreated: () => undefined,
    setRevoking: () => undefined,
  }),
}));

const render = (node: ReactNode) =>
  renderToStaticMarkup(
    <QueryClientProvider client={new QueryClient()}>{node}</QueryClientProvider>,
  );

describe('API keys on a server that withholds them', () => {
  it('says API keys are not part of the account and offers no form to make one', () => {
    const html = render(<ApiKeysCard />);
    expect(html).toContain(withheldText('api'));
    expect(html).not.toContain('Create key');
  });
});
