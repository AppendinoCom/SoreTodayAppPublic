import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { AccountCapabilities, Capability } from '../../api/types';
import { withheldText } from '../../instance/capabilityText';
import { CAPABILITIES_KEY } from '../../instance/useInstance';
import { ConnectPage } from './ConnectPage';

vi.mock('../../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));
vi.mock('../../ui/Notice', () => ({ useNotice: () => ({}), errorMessage: String }));
vi.mock('../../hosted', () => ({
  hostedWeb: {
    verifiedApp: () => null,
    capabilityNote: ({ granted }: Capability) => ({
      text: granted ? 'Until Friday' : 'Not any more',
      link: { to: '/account', label: 'More' },
    }),
  },
}));

function page(
  mode: AccountCapabilities['mode'],
  { granted = true, signIn = true }: { granted?: boolean; signIn?: boolean } = {},
): string {
  const api: Capability = { name: 'api', granted, source: null, until: null };
  const client = new QueryClient();
  client.setQueryData(CAPABILITIES_KEY, { mode, capabilities: [api] });
  client.setQueryData(['instance'], { mcp_sign_in: signIn, urls: {} });
  client.setQueryData(['connected-apps'], { connections: [] });
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter>
        <ConnectPage />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

const SET_UP = 'Copy instructions';

describe('Connect AI', () => {
  it('leads to the API keys whatever the account may do', () => {
    const pages = [
      page('open'),
      page('open', { signIn: false }),
      page('open', { granted: false }),
      page('managed'),
      page('managed', { granted: false }),
    ];
    for (const html of pages) expect(html.split('href="/developers"')).toHaveLength(2);
  });

  it('is as it was on a server where every account has everything', () => {
    const html = page('open');
    expect(html).toContain(SET_UP);
    expect(html).not.toContain('Until Friday');
    expect(page('open', { signIn: false })).toContain('connect by signing in yet');
  });

  it('offers nothing to set up to an account without the API, and keeps its apps', () => {
    const plain = page('open', { granted: false });
    expect(plain).toContain(withheldText('api'));
    const html = page('managed', { granted: false });
    expect(html).toContain('Not any more');
    expect(html).toContain('href="/account"');
    for (const locked of [plain, html]) {
      expect(locked).not.toContain(SET_UP);
      expect(locked).toContain('Connected apps');
    }
  });

  it('says on a trial until when, over the instructions', () => {
    const html = page('managed');
    expect(html).toContain('Until Friday');
    expect(html).toContain(SET_UP);
  });
});
