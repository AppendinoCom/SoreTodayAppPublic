import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it, vi } from 'vitest';
import type { ConnectedApp } from '../../api/types';

vi.mock('../../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));
vi.mock('../../ui/Notice', () => ({ useNotice: () => ({}) }));
vi.mock('../../hosted', () => ({
  hostedWeb: {
    verifiedApp: (key: string) =>
      key === 'kettle' ? { name: 'Kettle', sees: [], seesShort: 'Sees the kettle' } : null,
  },
}));

const { ConnectedApps } = await import('./ConnectedApps');

const app = (over: Partial<ConnectedApp>): ConnectedApp => ({
  ...{ id: 'a', client_name: 'Claude', redirect_host: 'claude.ai', scopes: ['read', 'write'] },
  ...{ created_at: '2026-12-24T08:00:00Z', last_used_at: null, verified: null },
  ...over,
});

function list(connections: ConnectedApp[]): string {
  const client = new QueryClient();
  client.setQueryData(['connected-apps'], { connections });
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <ConnectedApps />
    </QueryClientProvider>,
  );
}

describe('the connected apps', () => {
  it('say what each may do, a checked one in words of its own', () => {
    const kettle = { client_name: 'Kettle', verified: 'kettle', scopes: [] };
    const html = list([app({ id: 'k', ...kettle }), app({})]);
    expect(html).toContain('Sees the kettle · claude.ai');
    expect(html).toContain('aria-label="Disconnect Kettle"');
    expect(html).toContain('Read and change · claude.ai');
    expect(html).not.toContain('Read only');
    expect(list([app({ scopes: ['read'] })])).toContain('Read only · claude.ai');
  });

  it('make nothing up about a checked app without words', () => {
    expect(list([app({ verified: 'another', scopes: [] })])).toContain('Checked app · claude.ai');
  });
});
