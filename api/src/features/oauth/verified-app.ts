import type { ConnectionView, OAuthService } from './oauth.service.js';

/**
 * An app the owner of this server has checked and set up. Unlike an app that registers itself it
 * has a client of its own with a secret, and what it may read is not `read` or `write`: its tokens
 * open only the routes made for it.
 */
export interface VerifiedApp {
  clientId: string;
  service: OAuthService;
}

const newestFirst = (a: ConnectionView, b: ConnectionView): number =>
  b.created_at.localeCompare(a.created_at) || a.id.localeCompare(b.id);

/** Every app that signs in to an account, the checked one beside those that registered themselves. */
export function withVerifiedApp(service: OAuthService, app: VerifiedApp | null): OAuthService {
  if (app === null) return service;
  const of = (clientId: string | undefined) => (clientId === app.clientId ? app.service : service);
  return {
    consent: (request) => of(request.client_id).consent(request),
    allow: (userId, request, scopes) => of(request.client_id).allow(userId, request, scopes),
    deny: (request) => of(request.client_id).deny(request),
    exchangeCode: (input) => of(input.clientId).exchangeCode(input),
    refresh: (input) => of(input.clientId).refresh(input),
    async connections(userId) {
      const own = await service.connections(userId);
      return [...own, ...(await app.service.connections(userId))].sort(newestFirst);
    },
    disconnect: async (userId, id) =>
      (await service.disconnect(userId, id)) || app.service.disconnect(userId, id),
  };
}
