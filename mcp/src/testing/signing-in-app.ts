import {
  Client,
  StreamableHTTPClientTransport,
  type OAuthClientProvider,
} from '@modelcontextprotocol/client';
import type { McpHttp } from '../http-handler.js';
import type { ApiUnderTest } from './api-bridge.js';

export const MCP_URL = 'https://mcp.soretoday.test/mcp';
const API_HOST = 'api.soretoday.test';

type Tokens = Awaited<ReturnType<NonNullable<OAuthClientProvider['tokens']>>>;
type Known = Awaited<ReturnType<OAuthClientProvider['clientInformation']>>;
type Discovery = Awaited<ReturnType<NonNullable<OAuthClientProvider['discoveryState']>>>;

/** What an assistant keeps between requests, as the SDK of its MCP client wants it. */
export class AppMemory implements OAuthClientProvider {
  readonly redirectUrl = 'http://localhost:51234/callback';
  readonly clientMetadata = {
    client_name: 'Test Assistant',
    redirect_uris: [this.redirectUrl],
    grant_types: ['authorization_code', 'refresh_token'],
    response_types: ['code'],
    token_endpoint_auth_method: 'none',
  };
  /** Where the browser of the person was sent to sign in. */
  sentTo: URL | null = null;
  saved: Tokens;
  private known: Known;
  private verifier = '';
  private found: Discovery;

  state = () => 'the-state';
  clientInformation = () => this.known;
  saveClientInformation = (known: NonNullable<Known>) => void (this.known = known);
  tokens = () => this.saved;
  saveTokens = (tokens: NonNullable<Tokens>) => void (this.saved = tokens);
  redirectToAuthorization = (url: URL) => void (this.sentTo = url);
  saveCodeVerifier = (verifier: string) => void (this.verifier = verifier);
  codeVerifier = () => this.verifier;
  saveDiscoveryState = (found: NonNullable<Discovery>) => void (this.found = found);
  discoveryState = () => this.found;
  /** Called when the server says a token is no longer good. */
  invalidateCredentials = (what: string) => {
    if (what === 'all' || what === 'tokens') this.saved = undefined;
    if (what === 'all' || what === 'client') this.known = undefined;
  };
}

/** The internet of a test: the MCP server and the API at their public addresses, nothing else. */
export function networkOf(under: ApiUnderTest, mcp: McpHttp) {
  return async (input: string | URL, init: RequestInit = {}): Promise<Response> => {
    const url = new URL(input);
    if (url.host === new URL(MCP_URL).host) return mcp.fetch(new Request(url, init));
    if (url.host === API_HOST) return under.fetch(url.toString(), init);
    throw new Error(`No such server in the test: ${url.host}`);
  };
}

/** An MCP client of the hosted server that only knows its address. */
export function openTransport(network: ReturnType<typeof networkOf>, memory: AppMemory) {
  return {
    client: new Client({ name: 'test-assistant', version: '1.0.0' }),
    transport: new StreamableHTTPClientTransport(new URL(MCP_URL), {
      fetch: network,
      authProvider: memory,
    }),
  };
}

/** The person on the consent page: allows what was asked (or less) and is sent back to the app. */
export async function allow(
  under: ApiUnderTest,
  userId: string,
  page: URL,
  scopes: string[],
): Promise<URLSearchParams> {
  const request = Object.fromEntries(page.searchParams);
  const answer = await under.api.call(userId, 'POST', '/v1/oauth/decision', {
    request,
    allow: true,
    scopes,
  });
  if (answer.statusCode !== 200) throw new Error(answer.body);
  return new URL((answer.json() as { redirect_to: string }).redirect_to).searchParams;
}
