import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import { ApiProblem } from '../../../api/client';
import type { Capability, OAuthConsent } from '../../../api/types';
import { CAPABILITIES_KEY } from '../../../instance/useInstance';
import { requestFrom } from './authorizeRequest';

vi.mock('../../../auth/AuthProvider', () => ({
  useAuth: () => ({ api: {}, user: { id: 'u', email: 'lifter@example.com' } }),
}));
const WORDS = {
  name: 'Kettle',
  url: 'https://kettle.test',
  sees: ['The day of the week', 'The colour of the kettle'],
  seesShort: 'Sees the kettle',
};
vi.mock('../../../hosted', () => ({
  hostedWeb: {
    verifiedApp: (key: string) => (key === 'kettle' ? WORDS : null),
    capabilityNote: () => ({
      text: 'Allowing it begins the trial',
      link: { to: '/a', label: 'More' },
    }),
  },
}));

const { AuthorizePage } = await import('./AuthorizePage');

const SEARCH =
  '?response_type=code&client_id=c&redirect_uri=https%3A%2F%2Fapi.kettle.test%2Fcb&code_challenge=x&code_challenge_method=S256&scope=partner.read';

const KEY = ['oauth-consent', requestFrom(SEARCH)];

/** The page once the API has said who asks. */
function page(consent: OAuthConsent, client = new QueryClient()): string {
  client.setQueryData(KEY, consent);
  return drawn(client);
}

/** The page once the API has refused. */
async function refused(problem: ApiProblem): Promise<string> {
  // Drawn as it stands, not as a page that has just begun to ask again.
  const client = new QueryClient({ defaultOptions: { queries: { retryOnMount: false } } });
  const queryFn = () => Promise.reject(problem);
  await client.prefetchQuery({ queryKey: KEY, queryFn, retry: false });
  return drawn(client);
}

function drawn(client: QueryClient): string {
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter initialEntries={[`/authorize${SEARCH}`]}>
        <AuthorizePage />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

const kettle: OAuthConsent = {
  ...{ client_name: 'Kettle', verified: 'kettle', scopes: [] },
  ...{ redirect_host: 'api.kettle.test', on_device: false },
};
const assistant: OAuthConsent = {
  ...{ client_name: 'Claude', verified: null, scopes: ['read', 'write'] },
  ...{ redirect_host: 'claude.ai', on_device: false },
};

describe('the consent page', () => {
  it('names a checked app and all that it will see, with nothing to choose', () => {
    const html = page(kettle);
    expect(html).toContain('Connect Kettle to Sore Today?');
    expect(html).toMatch(
      /<a href="https:\/\/kettle\.test"[^>]*>Kettle<\/a> is an app checked by Sore Today\./,
    );
    for (const thing of WORDS.sees) expect(html).toContain(thing);
    expect(html).toContain('lifter@example.com');
    expect(html).toContain('api.kettle.test');
    expect(html).toContain('Allow');
    expect(html).not.toContain('type="radio"');
    expect(html).not.toContain('Read and change');
  });

  it('asks about any other app as before, whatever it calls itself', () => {
    const html = page({ ...assistant, client_name: 'Kettle' });
    expect(html).toContain('type="radio"');
    expect(html).toContain('Read and change');
    expect(html).not.toContain('checked by Sore Today');
    expect(page({ ...assistant, scopes: ['read'] })).not.toContain('type="radio"');
  });

  it('says before an assistant is allowed what that begins, and not for a checked app', () => {
    const client = new QueryClient();
    const api: Capability = { name: 'api', granted: true, source: 'trial', until: null };
    client.setQueryData(CAPABILITIES_KEY, { mode: 'managed', capabilities: [api] });
    expect(page(assistant, client)).toContain('Allowing it begins the trial');
    expect(page(kettle, client)).not.toContain('Allowing it begins the trial');
  });

  it('leads an account that may not connect anything to what it has', async () => {
    const help_url = 'https://web.example.com/account';
    const body = { title: 'Not any more.', help_url };
    const locked = new ApiProblem(body.title, 403, 'capability_required', null, 'api', body);
    const html = await refused(locked);
    expect(html).toContain('Not any more.');
    expect(html).toContain(`href="${help_url}"`);
    const unknown = await refused(new ApiProblem('x', 404, 'not_found'));
    expect(unknown).toContain('href="/connect"');
  });

  it('lets nobody allow a checked app it has no words for', () => {
    const html = page({ ...kettle, verified: 'another' });
    expect(html).toContain('This app cannot connect');
    expect(html).not.toContain('Allow');
  });
});
