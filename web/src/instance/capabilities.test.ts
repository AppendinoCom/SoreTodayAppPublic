import { afterEach, describe, expect, it, vi } from 'vitest';
import { ApiClient, ApiProblem } from '../api/client';
import type { AccountCapabilities } from '../api/types';
import { withheldText } from './capabilityText';
import { isWithheld } from './useInstance';

const open: AccountCapabilities = {
  mode: 'open',
  capabilities: (['sync', 'api', 'coach', 'publish'] as const).map((name) => ({
    name,
    granted: true,
    source: 'instance',
    until: null,
  })),
};

afterEach(() => vi.unstubAllGlobals());

describe('capabilities in the web', () => {
  it('mark a feature off only when the server said so', () => {
    expect(isWithheld(undefined, 'sync')).toBe(false);
    expect(isWithheld(open, 'sync')).toBe(false);
    const noSync: AccountCapabilities = {
      ...open,
      capabilities: open.capabilities.map((c) =>
        c.name === 'sync' ? { ...c, granted: false, source: null } : c,
      ),
    };
    expect(isWithheld(noSync, 'sync')).toBe(true);
    expect(isWithheld(noSync, 'api')).toBe(false);
  });

  /** What a request the server refuses becomes. */
  async function refused(more: object = {}): Promise<unknown> {
    const body = { code: 'capability_required', capability: 'api', title: 'x', status: 403 };
    vi.stubGlobal(
      'fetch',
      vi.fn(async () => Response.json({ ...body, ...more }, { status: 403 })),
    );
    const client = new ApiClient('http://api.test', {
      accessToken: async () => 't',
      refresh: async () => null,
    });
    return client.get('/v1/api-keys').catch((error: unknown) => error);
  }

  it('keep the words of a server that has a page behind them', async () => {
    const help_url = 'https://web.example.com/account';
    const problem = await refused({ title: 'Not any more.', help_url });
    expect(problem).toMatchObject({ message: 'Not any more.', body: { help_url } });
  });

  it('turn capability_required into a plain sentence', async () => {
    const problem = await refused();
    expect(problem).toBeInstanceOf(ApiProblem);
    expect(problem).toMatchObject({ code: 'capability_required', capability: 'api' });
    expect((problem as ApiProblem).message).toBe(withheldText('api'));
    expect(withheldText('unknown')).toBe('This account may not use this on this server.');
  });
});
