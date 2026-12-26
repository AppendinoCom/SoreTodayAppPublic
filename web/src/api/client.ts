import { withheldText } from '../instance/capabilityText';
import type { ApiErrorBody } from './types';
import { problemText } from './problemText';
import { t } from '../text/text';

export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';

export type QueryValue = string | number | boolean | null | undefined;

export interface TokenSource {
  accessToken(): Promise<string | null>;
  refresh(): Promise<string | null>;
}

export interface RequestOptions {
  query?: Record<string, QueryValue> | undefined;
  body?: unknown;
  signal?: AbortSignal | undefined;
  /** Goes through even when the page is closed meanwhile; for small bodies only. */
  keepalive?: boolean | undefined;
  /** Gives up after this long, the renewal of the sign-in included; for a weak signal. */
  timeoutMs?: number | undefined;
}

/** A problem response of the API (RFC 9457); `code` is the stable machine-readable part. */
export class ApiProblem extends Error {
  constructor(
    message: string,
    readonly status: number,
    readonly code: string,
    readonly requestId: string | null = null,
    /** With `capability_required`: what the account may not use on this server (ADR 0002). */
    readonly capability: string | null = null,
    /** What else the API says about it. */
    readonly body: ApiErrorBody = {},
  ) {
    super(message);
    this.name = 'ApiProblem';
  }
}

/** The passing kind of statuses: the sign-in could not be renewed, too slow, too many. */
const PASSING = [401, 408, 429];

/** Whether a request failed for want of a server or a signal, so it is worth asking again. */
export const isUnreachable = (error: unknown): boolean =>
  error instanceof ApiProblem
    ? error.status >= 500 || PASSING.includes(error.status)
    : error !== null && error !== undefined;

/** The work, or a failure once it took too long. */
async function within<T>(ms: number, work: (signal: AbortSignal) => Promise<T>): Promise<T> {
  const signal = AbortSignal.timeout(ms);
  const tooLong = new Promise<never>((_resolve, reject) =>
    signal.addEventListener('abort', () =>
      reject(new Error(t('The server did not answer in time.'))),
    ),
  );
  return Promise.race([work(signal), tooLong]);
}

function queryString(query: Record<string, QueryValue> | undefined): string {
  if (!query) return '';
  const params = new URLSearchParams();
  for (const [key, value] of Object.entries(query)) {
    if (value === undefined || value === null || value === '') continue;
    params.set(key, String(value));
  }
  const text = params.toString();
  return text ? `?${text}` : '';
}

async function problemOf(response: Response): Promise<ApiProblem> {
  let body: ApiErrorBody = {};
  try {
    body = (await response.json()) as ApiErrorBody;
  } catch {
    // Not a problem document (proxy error, network page); fall back to the status.
  }
  const code = body.code ?? 'http_error';
  const capability = body.capability ?? null;
  // The server decides what an account may do; the web says so in plain words, or in the words of
  // a server that has some of its own and a page behind them.
  const title =
    code === 'capability_required' && body.help_url === undefined
      ? withheldText(capability)
      : body.title === undefined
        ? response.statusText || t('Request failed')
        : problemText(body.title);
  return new ApiProblem(title, response.status, code, body.request_id ?? null, capability, body);
}

function contentTypeOf(response: Response): string {
  return response.headers.get('content-type') ?? '';
}

/** What is made of an answer before anyone reads it, by the path it came from. */
export type AnswerReader = <T>(path: string, answer: T) => T;

const asWritten: AnswerReader = (_path, answer) => answer;

/** Thin fetch client: bearer token, one refresh-and-retry on 401, problem details as errors. */
export class ApiClient {
  private clientId: string | null = null;

  constructor(
    private readonly baseUrl: string,
    private readonly tokens: TokenSource,
    private readonly read: AnswerReader = asWritten,
  ) {}

  /** When set, every request names this client of the signed-in coach (`X-SoreToday-Client`). */
  setClientId(clientId: string | null): void {
    this.clientId = clientId;
  }

  /** A client that names `clientId` on every request, whatever the portal's active client is. */
  forClient(clientId: string): ApiClient {
    const scoped = new ApiClient(this.baseUrl, this.tokens, this.read);
    scoped.setClientId(clientId);
    return scoped;
  }

  /** The signed-in person's own account, also while the portal acts for a client. */
  own(): ApiClient {
    return new ApiClient(this.baseUrl, this.tokens, this.read);
  }

  private async send(
    method: HttpMethod,
    path: string,
    options: RequestOptions,
    token: string | null,
  ) {
    const headers: Record<string, string> = { Accept: 'application/json' };
    if (token) headers.Authorization = `Bearer ${token}`;
    if (this.clientId) headers['X-SoreToday-Client'] = this.clientId;
    if (options.body !== undefined) headers['Content-Type'] = 'application/json';
    return fetch(`${this.baseUrl}${path}${queryString(options.query)}`, {
      method,
      headers,
      body: options.body === undefined ? undefined : JSON.stringify(options.body),
      signal: options.signal,
      ...(options.keepalive && { keepalive: true }),
    });
  }

  private async authed(
    method: HttpMethod,
    path: string,
    options: RequestOptions,
  ): Promise<Response> {
    let token = await this.tokens.accessToken();
    let response = await this.send(method, path, options, token);
    if (response.status === 401) {
      token = await this.tokens.refresh();
      if (token) response = await this.send(method, path, options, token);
    }
    if (!response.ok) throw await problemOf(response);
    return response;
  }

  request<T>(method: HttpMethod, path: string, options: RequestOptions = {}): Promise<T> {
    const { timeoutMs, ...rest } = options;
    if (timeoutMs === undefined) return this.answer<T>(method, path, rest);
    return within(timeoutMs, (signal) => this.answer<T>(method, path, { ...rest, signal }));
  }

  private async answer<T>(method: HttpMethod, path: string, options: RequestOptions): Promise<T> {
    const response = await this.authed(method, path, options);
    if (response.status === 204) return undefined as T;
    if (contentTypeOf(response).includes('json'))
      return this.read(path, (await response.json()) as T);
    return undefined as T;
  }

  get<T>(path: string, query?: Record<string, QueryValue>): Promise<T> {
    return this.request<T>('GET', path, { query });
  }

  post<T>(path: string, body?: unknown): Promise<T> {
    return this.request<T>('POST', path, { body });
  }

  patch<T>(path: string, body: unknown): Promise<T> {
    return this.request<T>('PATCH', path, { body });
  }

  put<T>(path: string, body: unknown): Promise<T> {
    return this.request<T>('PUT', path, { body });
  }

  delete<T = void>(path: string): Promise<T> {
    return this.request<T>('DELETE', path);
  }

  /** Downloads a file (the backup) and returns its bytes and suggested filename. */
  async download(path: string): Promise<{ blob: Blob; filename: string | null }> {
    const response = await this.authed('GET', path, {});
    const disposition = response.headers.get('content-disposition') ?? '';
    const match = /filename="([^"]+)"/.exec(disposition);
    return { blob: await response.blob(), filename: match?.[1] ?? null };
  }
}
