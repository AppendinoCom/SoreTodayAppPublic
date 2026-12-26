import { describe, expect, it } from 'vitest';
import { createAuthAdmin } from './auth-admin.js';

describe('auth admin', () => {
  it('does nothing without a service-role key', async () => {
    const admin = createAuthAdmin('https://x.supabase.co', undefined, () => {
      throw new Error('no call expected');
    });
    expect(await admin.deleteUser('u')).toBe('not_configured');
  });

  it('deletes the user through the admin API with the service-role key', async () => {
    const calls: { url: string; init: RequestInit | undefined }[] = [];
    const answers = [
      new Response(null, { status: 200 }),
      new Response(null, { status: 404 }),
      new Response(null, { status: 500 }),
    ];
    const admin = createAuthAdmin(
      'https://x.supabase.co',
      'service-role-key-for-tests',
      async (url, init) => {
        calls.push({ url: String(url), init });
        return answers.shift() ?? new Response(null, { status: 500 });
      },
    );
    expect(await admin.deleteUser('u-1')).toBe('deleted');
    expect(calls[0]?.url).toBe('https://x.supabase.co/auth/v1/admin/users/u-1');
    expect(calls[0]?.init?.method).toBe('DELETE');
    expect(await admin.deleteUser('u-1')).toBe('deleted');
    expect(await admin.deleteUser('u-1')).toBe('failed');
    const broken = createAuthAdmin(
      'https://x.supabase.co',
      'service-role-key-for-tests',
      async () => {
        throw new Error('offline');
      },
    );
    expect(await broken.deleteUser('u')).toBe('failed');
  });
});
