/**
 * A small client of the Sore Today REST API (api/openapi/openapi.json), authorised with the token
 * of a connected app or an API key. The MCP server never touches the database: every tool is one
 * or two API calls, so the API keeps checking scopes, row-level security, rate limits and the
 * sync rules.
 */

export type FetchLike = (input: string, init: RequestInit) => Promise<Response>;

export interface ApiClientOptions {
  /** Base URL of the API, e.g. `https://api.example.com` (no trailing `/v1`). */
  baseUrl: string;
  /** The token of a connected app (`sta_…`) or an API key (`stk_…`). */
  apiKey: string;
  fetch?: FetchLike;
  /** When set, sends `X-SoreToday-Client`: a coach acting for one active client. */
  clientId?: string;
}

export type Query = Record<string, string | number | boolean | undefined>;

export interface ApiClient {
  get<T>(path: string, query?: Query): Promise<T>;
  send<T>(method: 'POST' | 'PUT' | 'PATCH' | 'DELETE', path: string, body?: unknown): Promise<T>;
  /** The same client, scoped to one client of the key's coach. */
  withClient(clientId: string): ApiClient;
}

/** An answer of the API other than 2xx, with its problem details (RFC 9457). */
export class ApiCallError extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
    /** With `capability_required`: what the account may not use on this server (ADR 0002). */
    readonly capability: string | null = null,
    /** With `capability_required`: the page where the lifter sees and changes what they may use. */
    readonly helpUrl: string | null = null,
  ) {
    super(message);
    this.name = 'ApiCallError';
  }
}

function urlOf(baseUrl: string, path: string, query: Query = {}): string {
  const url = new URL(path, baseUrl.endsWith('/') ? baseUrl : `${baseUrl}/`);
  for (const [key, value] of Object.entries(query))
    if (value !== undefined) url.searchParams.set(key, String(value));
  return url.toString();
}

async function problemOf(response: Response): Promise<ApiCallError> {
  let code = 'http_error';
  let message = `The API answered ${response.status}`;
  let capability: string | null = null;
  let helpUrl: string | null = null;
  try {
    const problem = (await response.json()) as {
      code?: unknown;
      title?: unknown;
      detail?: unknown;
      capability?: unknown;
      help_url?: unknown;
    };
    if (typeof problem.code === 'string') code = problem.code;
    if (typeof problem.capability === 'string') capability = problem.capability;
    if (typeof problem.help_url === 'string') helpUrl = problem.help_url;
    const text = [problem.title, problem.detail].filter((p) => typeof p === 'string').join(': ');
    if (text !== '') message = text;
  } catch {
    // Not JSON: keep the status alone.
  }
  return new ApiCallError(response.status, code, message, capability, helpUrl);
}

export function createApiClient(options: ApiClientOptions): ApiClient {
  const doFetch: FetchLike = options.fetch ?? ((input, init) => fetch(input, init));
  async function call<T>(method: string, url: string, body?: unknown): Promise<T> {
    const headers: Record<string, string> = {
      authorization: `Bearer ${options.apiKey}`,
      accept: 'application/json',
    };
    if (options.clientId !== undefined) headers['x-soretoday-client'] = options.clientId;
    if (body !== undefined) headers['content-type'] = 'application/json';
    const response = await doFetch(url, {
      method,
      headers,
      ...(body !== undefined && { body: JSON.stringify(body) }),
    });
    if (!response.ok) throw await problemOf(response);
    if (response.status === 204) return null as T;
    return (await response.json()) as T;
  }
  return {
    get: (path, query) => call('GET', urlOf(options.baseUrl, path, query)),
    send: (method, path, body) => call(method, urlOf(options.baseUrl, path), body),
    withClient: (clientId) => createApiClient({ ...options, clientId }),
  };
}
