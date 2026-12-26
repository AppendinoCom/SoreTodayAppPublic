import { afterEach, describe, expect, it, vi } from 'vitest';
import { ApiClient } from './client';

describe('a coach acting for a client', () => {
  afterEach(() => vi.unstubAllGlobals());

  it('still lets apps into their own account only', async () => {
    const clients: (string | null)[] = [];
    vi.stubGlobal('fetch', (_url: string, init: RequestInit) => {
      clients.push(new Headers(init.headers).get('X-SoreToday-Client'));
      return Promise.resolve(Response.json({}));
    });
    const api = new ApiClient('https://api.test', {
      accessToken: async () => 'token',
      refresh: async () => null,
    });
    api.setClientId('sam');
    await api.get('/v1/workouts');
    await api.own().get('/v1/oauth/connections');
    expect(clients).toEqual(['sam', null]);
  });
});
