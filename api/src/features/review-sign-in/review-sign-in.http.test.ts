import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from 'vitest';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { LOCKED_MS, MAX_WRONG_CODES } from './lockout.js';
import { OneTimeCodeError, type OneTimeCodes } from './one-time-codes.js';
import { REVIEW_SIGN_IN } from './review-sign-in.routes.js';

const EMAIL = 'review@example.test';
const CODE = '80412975';
const ONE_TIME = '551907';
const serviceRoleKey = 'service-role-key-for-tests';

const oneTimeCodes = vi.fn<OneTimeCodes>();
const lines: string[] = [];
let now = new Date('2026-12-25T10:00:00Z');
let api: TestApi;

beforeAll(async () => {
  api = await startTestApi({
    config: { review: { email: EMAIL, code: CODE }, serviceRoleKey, logLevel: 'info' },
    now: () => now,
    dependencies: { oneTimeCodes, logStream: { write: (line) => void lines.push(line) } },
  });
});
beforeEach(() => {
  // Past any lock an earlier test left.
  now = new Date(now.getTime() + 2 * LOCKED_MS);
  oneTimeCodes.mockReset().mockResolvedValue(ONE_TIME);
  lines.length = 0;
});
afterAll(() => api.close());

const signIn = (email: unknown, code: unknown, to = api) =>
  to.app.inject({ method: 'POST', url: REVIEW_SIGN_IN, payload: { email, code } });

/** The answer without what differs in every one. */
async function answerOf(response: ReturnType<typeof signIn>) {
  const { statusCode, body } = await response;
  const problem = JSON.parse(body) as Record<string, unknown>;
  return { statusCode, problem: { ...problem, request_id: 'any' } };
}

describe('the reviewers’ sign-in', () => {
  it('gives a fresh one-time code for the address and the code', async () => {
    const response = await signIn(' Review@Example.test ', CODE);
    expect([response.statusCode, response.json()]).toEqual([200, { code: ONE_TIME }]);
    expect(response.headers['cache-control']).toBe('no-store');
    expect(oneTimeCodes).toHaveBeenCalledExactlyOnceWith(EMAIL);
  });

  it('answers another address and a wrong code like a path that is not there', async () => {
    const missing = await answerOf(
      api.app.inject({ method: 'POST', url: '/v1/auth/nothing-here', payload: {} }),
    );
    expect(missing.statusCode).toBe(404);
    expect(await answerOf(signIn('anna@example.test', CODE))).toEqual(missing);
    expect(await answerOf(signIn(EMAIL, '00000000'))).toEqual(missing);
    expect(await answerOf(signIn(EMAIL, undefined))).toEqual(missing);
    expect(oneTimeCodes).not.toHaveBeenCalled();
  });

  it('locks after five wrong codes, for a quarter of an hour, whatever is typed', async () => {
    for (let i = 0; i < MAX_WRONG_CODES; i++) await signIn(EMAIL, '00000000');
    expect((await signIn(EMAIL, CODE)).statusCode).toBe(404);
    expect(oneTimeCodes).not.toHaveBeenCalled();

    now = new Date(now.getTime() + LOCKED_MS);
    expect((await signIn(EMAIL, CODE)).statusCode).toBe(200);
  });

  it('counts wrong codes in a row, and other addresses not at all', async () => {
    for (let round = 0; round < 2; round++) {
      for (let i = 1; i < MAX_WRONG_CODES; i++) await signIn(EMAIL, '00000000');
      for (let i = 0; i < MAX_WRONG_CODES; i++) await signIn('anna@example.test', '00000000');
      expect((await signIn(EMAIL, CODE)).statusCode).toBe(200);
    }
  });

  it('says so when Supabase gives no code', async () => {
    oneTimeCodes.mockRejectedValue(new OneTimeCodeError('Supabase answered 500'));
    const response = await signIn(EMAIL, CODE);
    expect(response.statusCode).toBe(502);
    expect(response.json()).toMatchObject({ code: 'sign_in_unavailable' });
  });

  it('never logs a code or an address', async () => {
    await signIn(EMAIL, CODE);
    // Not a run of one digit: the measured time of an answer in the log ends in those.
    const wrong = '83629174';
    await signIn(EMAIL, wrong);
    await signIn('anna@example.test', CODE);
    const log = lines.join('');
    expect(log).toContain('review sign-in: wrong code');
    for (const secret of [CODE, ONE_TIME, wrong, EMAIL, 'anna@example.test']) {
      expect(log).not.toContain(secret);
    }
  });
});

describe('a server without a review account', () => {
  it.each([
    ['its address', { review: { email: null, code: CODE }, serviceRoleKey }],
    ['its code', { review: { email: EMAIL, code: null }, serviceRoleKey }],
    ['a service-role key', { review: { email: EMAIL, code: CODE }, serviceRoleKey: undefined }],
  ])('has no such route without %s', async (_, config) => {
    const other = await startTestApi({ config, dependencies: { oneTimeCodes } });
    try {
      expect((await signIn(EMAIL, CODE, other)).statusCode).toBe(404);
      expect(other.app.hasRoute({ method: 'POST', url: REVIEW_SIGN_IN })).toBe(false);
      expect(oneTimeCodes).not.toHaveBeenCalled();
    } finally {
      await other.close();
    }
  });
});
