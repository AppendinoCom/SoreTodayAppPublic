import type { FastifyInstance } from 'fastify';

export type InProcessFetch = (input: string, init: RequestInit) => Promise<Response>;

/** What the callers here send: JSON, or a form (the token request of a sign-in). */
function bodyText(body: NonNullable<RequestInit['body']>): string {
  if (typeof body === 'string') return body;
  if (body instanceof URLSearchParams) return body.toString();
  throw new Error('An in-process call sends text and forms only');
}

/**
 * `fetch` answered by the app itself, without the network: the same routes, sign-in, limits and
 * problem details as a call from outside. The host of the address does not matter.
 */
export function inProcessFetch(app: () => FastifyInstance): InProcessFetch {
  return async (input, init) => {
    const url = new URL(input);
    const answer = await app().inject({
      method: (init.method ?? 'GET') as 'GET',
      url: url.pathname + url.search,
      headers: Object.fromEntries(new Headers(init.headers).entries()),
      ...(init.body !== undefined && init.body !== null && { payload: bodyText(init.body) }),
    });
    const headers = new Headers();
    for (const [name, value] of Object.entries(answer.headers))
      if (value !== undefined) headers.set(name, String(value));
    const empty = answer.statusCode === 204 || answer.body === '';
    return new Response(empty ? null : answer.body, { status: answer.statusCode, headers });
  };
}
