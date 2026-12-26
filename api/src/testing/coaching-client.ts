import { expect } from 'vitest';
import type { TestApi } from './http-harness.js';
import { signTestToken } from './tokens.js';

export type Method = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';

export interface Profile {
  user_id: string;
  member_id: string;
  display_name: string | null;
  coach: { user_id: string; relationship_id: string; member_id: string } | null;
}

export interface Relationship {
  id: string;
  status: string;
  coach: { user_id: string; member_id: string; display_name: string | null };
  client: { user_id: string; member_id: string; display_name: string | null };
}

/** Coaching calls against the test API that `currentApi` returns once the suite has started it. */
export function coachingClient(currentApi: () => TestApi) {
  /** Calls as `userId`, acting for `client` (the `X-SoreToday-Client` header) when given. */
  async function as(userId: string, method: Method, url: string, body?: unknown, client?: string) {
    const token = await signTestToken({ sub: userId });
    return currentApi().app.inject({
      method,
      url,
      headers: {
        authorization: `Bearer ${token}`,
        ...(client === undefined ? {} : { 'x-soretoday-client': client }),
      },
      ...(body === undefined ? {} : { payload: body as object }),
    });
  }

  async function profileOf(userId: string): Promise<Profile> {
    const response = await currentApi().call(userId, 'GET', '/v1/coach/profile');
    expect(response.statusCode, response.body).toBe(200);
    return response.json();
  }

  /** A new coach and client with an accepted coaching link; `lifter` is a client who has data. */
  async function linkedPair(lifter?: string) {
    const api = currentApi();
    const coach = await api.newUser();
    const client = lifter ?? (await api.newUser());
    await api.call(coach, 'PATCH', '/v1/coach/profile', { display_name: 'Coach A' });
    await api.call(client, 'PATCH', '/v1/coach/profile', { display_name: 'Client B' });
    const coachProfile = await profileOf(coach);
    const clientProfile = await profileOf(client);
    const requested = await api.call(coach, 'POST', '/v1/coach/relationships/request', {
      member_id: clientProfile.member_id,
    });
    expect(requested.statusCode, requested.body).toBe(201);
    const relationship = requested.json() as Relationship;
    const accepted = await api.call(
      client,
      'POST',
      `/v1/coach/relationships/${relationship.id}/accept`,
    );
    expect(accepted.statusCode, accepted.body).toBe(200);
    return { coach, client, coachProfile, clientProfile, relationship };
  }

  return { as, profileOf, linkedPair };
}
