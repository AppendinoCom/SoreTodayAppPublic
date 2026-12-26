import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';
import type { AccountCapabilities } from '../../api/types';
import { withheldText } from '../../instance/capabilityText';
import type * as InstanceHooks from '../../instance/useInstance';
import { OverviewCard } from './OverviewCard';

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

const render = (node: ReactNode) =>
  renderToStaticMarkup(
    <QueryClientProvider client={new QueryClient()}>{node}</QueryClientProvider>,
  );

describe('Sync on a server that withholds it', () => {
  it('says the account does not sync here instead of loading the overview', () => {
    const html = render(<OverviewCard />);
    expect(html).toContain(withheldText('sync'));
    expect(html).not.toContain('Reading server data');
  });
});
