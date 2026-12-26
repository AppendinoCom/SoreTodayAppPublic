import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { renderToStaticMarkup } from 'react-dom/server';
import { MemoryRouter } from 'react-router-dom';
import { describe, expect, it, vi } from 'vitest';
import type { AccountCapabilities, Capability } from '../api/types';
import { withheldText } from './capabilityText';
import { CAPABILITIES_KEY } from './useInstance';

vi.mock('../auth/AuthProvider', () => ({ useAuth: () => ({ api: {} }) }));
vi.mock('../hosted', () => ({
  hostedWeb: {
    capabilityNote: ({ name, granted }: Capability) =>
      name === 'publish'
        ? null
        : {
            text: granted ? 'Until Friday' : 'Not any more',
            link: { to: '/account', label: 'More' },
          },
  },
}));

const { CapabilityNote } = await import('./CapabilityNote');

type Answer = Pick<AccountCapabilities, 'mode'> & { granted: boolean };

/** The note about [name] once the server has answered; before it with no answer. */
function note(name: Capability['name'], answer?: Answer): string {
  const client = new QueryClient();
  if (answer) {
    const { mode, granted } = answer;
    const capability: Capability = { name, granted, source: granted ? 'grant' : null, until: null };
    const capabilities: AccountCapabilities = { mode, capabilities: [capability] };
    client.setQueryData(CAPABILITIES_KEY, capabilities);
  }
  return renderToStaticMarkup(
    <QueryClientProvider client={client}>
      <MemoryRouter>
        <CapabilityNote name={name} />
      </MemoryRouter>
    </QueryClientProvider>,
  );
}

describe('the note about a capability', () => {
  it('is nothing where every account has everything, and before the server answered', () => {
    expect(note('api', { mode: 'open', granted: true })).toBe('');
    expect(note('api')).toBe('');
  });

  it('is the web’s own sentence on a server that only withholds it', () => {
    const html = note('api', { mode: 'open', granted: false });
    expect(html).toContain(withheldText('api'));
    expect(html).not.toContain('Not any more');
    expect(html).not.toContain('href=');
  });

  it('is what the hosted server says, with the way to more', () => {
    const locked = note('api', { mode: 'managed', granted: false });
    expect(locked).toContain('Not any more');
    expect(locked).toContain('href="/account"');
    expect(locked).not.toContain(withheldText('api'));
    expect(note('coach', { mode: 'managed', granted: true })).toContain('Until Friday');
  });

  it('falls back to the web’s sentence where the hosted server has none', () => {
    expect(note('publish', { mode: 'managed', granted: true })).toBe('');
    expect(note('publish', { mode: 'managed', granted: false })).toContain(withheldText('publish'));
  });
});
