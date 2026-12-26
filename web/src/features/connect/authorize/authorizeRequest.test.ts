import { describe, expect, it } from 'vitest';
import { ApiProblem } from '../../../api/client';
import { decisionOf, refusalText, requestFrom } from './authorizeRequest';

const query = {
  response_type: 'code',
  client_id: 'app_abc',
  redirect_uri: 'https://claude.ai/api/mcp/auth_callback',
  code_challenge: 'c'.repeat(43),
  code_challenge_method: 'S256',
};
const search = (fields: Record<string, string>) => `?${new URLSearchParams(fields).toString()}`;

describe('the request an app sends a person with', () => {
  it('is passed on as it came, without what the server does not know', () => {
    expect(requestFrom(search({ ...query, state: 'a&b=c', utm: 'x' }))).toEqual({
      ...query,
      state: 'a&b=c',
    });
  });

  it('is nothing when a part is missing', () => {
    expect(requestFrom(search({ ...query, client_id: '' }))).toBeNull();
    expect(requestFrom('?response_type=code')).toBeNull();
    expect(requestFrom(search({ ...query, redirect_uri: '' }))).toBeNull();
  });

  it('is refused in plain words, or in those of the server', () => {
    expect(refusalText(new ApiProblem('x', 400, 'oauth_redirect_mismatch'))).toContain('nothing');
    expect(refusalText(new ApiProblem('Too many requests', 429, 'rate_limited'))).toBe(
      'Too many requests',
    );
  });

  it('is answered with the access the person picked, and with none for a checked app', () => {
    const request = { ...query };
    expect(decisionOf(request, true, 'write')).toMatchObject({ scopes: ['read', 'write'] });
    expect(decisionOf(request, true, 'read')).toMatchObject({ scopes: ['read'] });
    expect(decisionOf(request, false, null)).toEqual({ request, allow: false });
  });
});
