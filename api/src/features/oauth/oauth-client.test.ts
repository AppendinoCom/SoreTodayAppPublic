import { describe, expect, it } from 'vitest';
import {
  clientOf,
  isAllowedRedirect,
  mayRedirectTo,
  redirectTarget,
  registerClient,
} from './oauth-client.js';

describe('redirect addresses', () => {
  it('may be https, http on this device or an app of its own', () => {
    for (const uri of [
      'https://claude.ai/api/mcp/auth_callback',
      'http://localhost:3118/callback',
      'http://127.0.0.1/callback',
      'http://[::1]:4000/callback',
      'cursor://anysphere.cursor-mcp/oauth/callback',
    ])
      expect(isAllowedRedirect(uri), uri).toBe(true);
  });

  it('may not run a script, leave the device unencrypted or carry a sign-in or a fragment', () => {
    for (const uri of [
      'javascript:alert(1)',
      'data:text/html,x',
      'http://example.com/callback',
      'http://localhost.example.com/callback',
      'https://user:pass@example.com/',
      'https://example.com/#x',
      '/callback',
      '',
    ])
      expect(isAllowedRedirect(uri), uri).toBe(false);
  });

  it('match exactly, on this device with any port', () => {
    const client = {
      name: 'x',
      redirectUris: ['https://a.example/cb', 'http://localhost/callback'],
    };
    expect(mayRedirectTo(client, 'https://a.example/cb')).toBe(true);
    expect(mayRedirectTo(client, 'https://a.example/cb/')).toBe(false);
    expect(mayRedirectTo(client, 'https://a.example/cb?x=1')).toBe(false);
    expect(mayRedirectTo(client, 'https://b.example/cb')).toBe(false);
    expect(mayRedirectTo(client, 'http://localhost:51234/callback')).toBe(true);
    expect(mayRedirectTo(client, 'http://127.0.0.1:51234/callback')).toBe(false);
    expect(mayRedirectTo(client, 'http://localhost:51234/other')).toBe(false);
  });

  it('are named by their host, and said to be on the device when they are', () => {
    expect(redirectTarget('https://claude.ai/api/mcp/auth_callback')).toEqual({
      host: 'claude.ai',
      device: false,
    });
    expect(redirectTarget('http://localhost:3118/callback')).toEqual({
      host: 'localhost',
      device: true,
    });
    expect(redirectTarget('cursor://anysphere.cursor-mcp/oauth/callback')).toEqual({
      host: 'cursor://anysphere.cursor-mcp',
      device: true,
    });
  });
});

describe('a client id', () => {
  it('holds its registration, whatever the name is written in', () => {
    const uris = ['https://claude.ai/api/mcp/auth_callback'];
    const { clientId } = registerClient({ client_name: 'Môj asistent', redirect_uris: uris });
    expect(clientOf(clientId)).toEqual({ name: 'Môj asistent', redirectUris: uris });
  });

  it('gives a name that is one short line of plain text', () => {
    const { client } = registerClient({
      client_name: `Claude\n\u202Eapp ${'x'.repeat(200)}`,
      redirect_uris: ['https://a.example/cb'],
    });
    expect(client.name).toMatch(/^Claude app x+$/);
    expect(client.name).toHaveLength(60);
    expect(registerClient({ redirect_uris: ['https://a.example/cb'] }).client.name).toBe('An app');
  });

  it('is checked again when it comes back', () => {
    const forged = (value: unknown) =>
      `app_${Buffer.from(JSON.stringify(value)).toString('base64url')}`;
    expect(clientOf(forged({ n: 'x', r: ['javascript:alert(1)'] }))).toBeNull();
    expect(clientOf(forged({ n: 'x', r: [] }))).toBeNull();
    expect(clientOf(forged('x'))).toBeNull();
    expect(clientOf('app_%%%')).toBeNull();
    expect(clientOf('https://claude.ai/client.json')).toBeNull();
  });
});
