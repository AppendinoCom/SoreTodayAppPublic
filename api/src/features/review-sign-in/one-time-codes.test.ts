import { describe, expect, it, vi } from 'vitest';
import { createOneTimeCodes, OneTimeCodeError } from './one-time-codes.js';

const answering = (status: number, body: unknown) =>
  vi.fn<typeof fetch>().mockResolvedValue(new Response(JSON.stringify(body), { status }));
const codes = (fetchImpl: typeof fetch) =>
  createOneTimeCodes('https://project.supabase.test', 'service-key', fetchImpl);

describe('one-time codes from Supabase', () => {
  it('asks the admin API for a magic link and takes its code', async () => {
    const fetchImpl = answering(200, { email_otp: '551907', verification_type: 'magiclink' });
    expect(await codes(fetchImpl)('review@example.test')).toBe('551907');

    const [url, init] = fetchImpl.mock.calls[0]!;
    expect(url).toBe('https://project.supabase.test/auth/v1/admin/generate_link');
    expect(init).toMatchObject({
      method: 'POST',
      headers: { apikey: 'service-key', authorization: 'Bearer service-key' },
    });
    expect(JSON.parse(init!.body as string)).toEqual({
      type: 'magiclink',
      email: 'review@example.test',
    });
  });

  it.each([
    ['a refusal', answering(403, { msg: 'no, 551907' }), 'Supabase answered 403'],
    ['no code', answering(200, { otp: '551907' }), 'Supabase answered without a code'],
    [
      'no connection',
      vi.fn<typeof fetch>().mockRejectedValue(new TypeError('to 551907')),
      'Supabase could not be reached: TypeError',
    ],
  ])('fails on %s without repeating the answer', async (_, fetchImpl, message) => {
    const asked = codes(fetchImpl)('review@example.test');
    await expect(asked).rejects.toThrow(OneTimeCodeError);
    await expect(asked).rejects.toThrow(message);
    await expect(asked).rejects.not.toThrow(/551907/);
  });
});
