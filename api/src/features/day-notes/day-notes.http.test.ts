import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';
import { device } from '../../testing/sync-client.js';

let api: TestApi;
let clock = Date.parse('2026-12-21T09:00:00Z');
const nextClock = () => new Date(clock++);
const { as, linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

const day = '2026-12-21';
const note = { day, body: 'Keep the squats at RIR 2 today.' };

describe("a coach's note for a client's day", () => {
  it('is written by the coach for the client, signed with the coach, and reaches the phone', async () => {
    const { coach, client } = await linkedPair();
    const put = await as(coach, 'PUT', '/v1/day-notes/n1', note, client);
    expect(put.statusCode, put.body).toBe(201);
    expect(put.json()).toMatchObject({
      ...note,
      author_id: coach,
      author_name: 'Coach A',
      read_at: null,
    });
    const pulled = await device(api, client).pullAll();
    expect(pulled.day_notes?.map((row) => row.id)).toEqual(['n1']);
  });

  it('cannot be written by the client, neither by REST nor by sync', async () => {
    const { coach, client } = await linkedPair();
    const own = await as(client, 'PUT', '/v1/day-notes/n2', note);
    expect(own.statusCode).toBe(403);
    expect(own.json().code).toBe('coach_only');
    await as(coach, 'PUT', '/v1/day-notes/n1', note, client);
    // The phone's clock is later than the coach's write, as it is when the client reads the note.
    const later = '2026-12-21T12:00:00.000000Z';
    const pushed = await device(api, client).push({
      day_notes: [
        {
          id: 'n1',
          updated_at: later,
          data: {
            ...note,
            body: 'Changed by the phone',
            author_id: client,
            written_at: later,
            read_at: later,
          },
        },
        { id: 'n-new', updated_at: later, data: { ...note, author_id: client, written_at: later } },
      ],
    });
    const reasons = Object.fromEntries(pushed.rejected.map((r) => [r.id, r.reason]));
    expect(reasons).toEqual({ n1: 'adjusted', 'n-new': 'stale' });
    const list = await api.call(client, 'GET', `/v1/day-notes?from=${day}&to=${day}`);
    const [kept] = list.json().notes;
    expect(kept.body).toBe(note.body);
    expect(kept.read_at).not.toBeNull();
  });

  it('is marked read by the client and the coach sees when; a new text clears the mark', async () => {
    const { coach, client } = await linkedPair();
    await as(coach, 'PUT', '/v1/day-notes/n1', note, client);
    const read = await api.call(client, 'POST', '/v1/day-notes/n1/read');
    expect(read.statusCode, read.body).toBe(200);
    const seen = await as(coach, 'GET', `/v1/day-notes?from=${day}&to=${day}`, undefined, client);
    expect(seen.json().notes[0].read_at).not.toBeNull();
    await as(coach, 'PUT', '/v1/day-notes/n1', { ...note, body: 'Squats at RIR 1.' }, client);
    const again = await as(coach, 'GET', `/v1/day-notes?from=${day}&to=${day}`, undefined, client);
    expect(again.json().notes[0]).toMatchObject({ body: 'Squats at RIR 1.', read_at: null });
    const coachRead = await as(coach, 'POST', '/v1/day-notes/n1/read', undefined, client);
    expect(coachRead.statusCode).toBe(403);
  });

  it('is gone for the client when the coach deletes it', async () => {
    const { coach, client } = await linkedPair();
    await as(coach, 'PUT', '/v1/day-notes/n1', note, client);
    expect((await as(coach, 'DELETE', '/v1/day-notes/n1', undefined, client)).statusCode).toBe(204);
    const list = await api.call(client, 'GET', `/v1/day-notes?from=${day}&to=${day}`);
    expect(list.json().notes).toEqual([]);
  });
});
