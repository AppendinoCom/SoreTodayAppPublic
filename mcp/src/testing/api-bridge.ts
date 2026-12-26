import { inProcessFetch } from '../../../api/src/in-process-fetch.js';
import type { FetchLike } from '../api-client.js';
import {
  startTestApi,
  type TestApi,
  type TestApiOptions,
} from '../../../api/src/testing/http-harness.js';

/** The real API over an in-process Postgres, reached through `inject` instead of the network. */
export interface ApiUnderTest {
  api: TestApi;
  fetch: FetchLike;
  /** A new lifter with one key of each scope. */
  lifter(): Promise<{ userId: string; readKey: string; writeKey: string }>;
}

export async function startApiUnderTest(options: TestApiOptions = {}): Promise<ApiUnderTest> {
  const api = await startTestApi({ now: () => new Date(), ...options });
  async function key(userId: string, scopes: string[]): Promise<string> {
    const made = await api.call(userId, 'POST', '/v1/api-keys', { name: scopes.join('+'), scopes });
    return (made.json() as { key: string }).key;
  }
  return {
    api,
    fetch: inProcessFetch(() => api.app),
    async lifter() {
      const userId = await api.newUser();
      return {
        userId,
        readKey: await key(userId, ['read']),
        writeKey: await key(userId, ['write']),
      };
    },
  };
}
