import { afterAll, beforeAll, beforeEach, describe, expect, it } from 'vitest';
import {
  CAPABILITY_NAMES,
  type CapabilityName,
  type CapabilityProvider,
} from '../capabilities/capabilities.js';
import { coachingClient } from '../../testing/coaching-client.js';
import { startTestApi, tickingClock, type TestApi } from '../../testing/http-harness.js';

const withheld = new Set<CapabilityName>();
const withholding: CapabilityProvider = {
  mode: 'open',
  of: async () =>
    CAPABILITY_NAMES.map((name) =>
      withheld.has(name)
        ? { name, granted: false, source: null, until: null }
        : { name, granted: true, source: 'instance', until: null },
    ),
};

let api: TestApi;
let slugs = 0;
const coaching = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({
    now: tickingClock('2026-12-21T08:00:00Z'),
    config: { webUrl: 'https://web.soretoday.test' },
    dependencies: {
      capabilities: withholding,
      newSlug: () => `share${String(++slugs).padStart(5, '2')}`.replace(/[01]/g, 'a'),
    },
  });
});
afterAll(() => api.close());
beforeEach(() => withheld.clear());

/** A lifter with a program using an own exercise, and two routines in a folder. */
async function lifterWithPlans(): Promise<string> {
  const user = await api.newUser();
  const ok = (response: { statusCode: number; body: string }) =>
    expect(response.statusCode, response.body).toBeLessThan(300);
  ok(
    await api.call(user, 'POST', '/v1/sync/push', {
      rows: {
        exercises: [
          {
            id: 'own.landmine',
            updated_at: '2026-12-20T08:00:00Z',
            deleted: false,
            data: { name: 'Landmine Press', primary_muscles: ['Front Delts'], source: 'own' },
          },
        ],
      },
    }),
  );
  ok(
    await api.call(user, 'POST', '/v1/programs', {
      document: {
        id: 'p1',
        name: 'Upper Lower',
        days: [
          {
            id: 'u',
            name: 'Upper',
            slots: [{ id: 'u1', exercise: 'own.landmine', sets: [{ x: 3, reps: '8' }] }],
          },
          {
            id: 'l',
            name: 'Lower',
            slots: [{ id: 'l1', exercise: 'lib.0032', sets: [{ x: 3, reps: '5' }] }],
          },
        ],
        weeks: [{ label: 'Week 1' }, { label: 'Deload', kind: 'deload' }],
      },
    }),
  );
  ok(await api.call(user, 'POST', '/v1/routine-folders', { id: 'home', name: 'Home' }));
  for (const [id, name] of [
    ['r1', 'Full Body'],
    ['r2', 'Core'],
  ]) {
    ok(
      await api.call(user, 'POST', '/v1/routines', {
        id,
        name,
        folder_id: 'home',
        slots: [{ exercise: 'lib.0025', sets: [{ x: 3, reps: '10' }] }],
      }),
    );
  }
  return user;
}

describe('public links', () => {
  it("signs a link made without an author with the lifter's name, as the app makes them", async () => {
    const user = await lifterWithPlans();
    await api.call(user, 'PATCH', '/v1/coach/profile', { display_name: 'Alex Lifter' });
    const named = await api.call(user, 'POST', '/v1/shares', { source: { program_id: 'p1' } });
    expect(named.json().author_name).toBe('Alex Lifter');
    const anonymous = await api.call(user, 'POST', '/v1/shares', {
      source: { routine_ids: ['r1'] },
      author_name: null,
    });
    expect(anonymous.json().author_name).toBeNull();
  });

  it('shares a program and anyone reads it by its link, with every exercise named', async () => {
    const user = await lifterWithPlans();
    const created = await api.call(user, 'POST', '/v1/shares', {
      source: { program_id: 'p1' },
      author_name: '  Coach Pat ',
    });
    expect(created.statusCode, created.body).toBe(201);
    const share = created.json();
    expect(share).toMatchObject({
      kind: 'program',
      name: 'Upper Lower',
      author_name: 'Coach Pat',
      listed: false,
      url: `https://web.soretoday.test/p/${share.slug}`,
      summary: { days: 2, weeks: 2, exercises: 2 },
    });
    const read = await api.anonymous('GET', `/v1/public/shares/${share.slug}`);
    expect(read.statusCode, read.body).toBe(200);
    expect(read.headers['cache-control']).toBe('public, max-age=60');
    const body = read.json();
    expect(body.plan.programs[0].program.id).toBe(`s.${share.slug}.p1`);
    expect(body.plan.exercises.map((e: { id: string }) => e.id)).toEqual(['own.landmine']);
    expect(body.exercises['own.landmine'].name).toBe('Landmine Press');
    expect(body.exercises['lib.0032'].name).toEqual(expect.any(String));
    expect(JSON.stringify(body)).not.toContain(user);
  });

  it('lists only listed shares in the library, finds them by words and pages them', async () => {
    const user = await lifterWithPlans();
    const make = async (name: string, listed: boolean) =>
      (
        await api.call(user, 'POST', '/v1/shares', {
          source: { folder_id: 'home' },
          name,
          listed,
        })
      ).json();
    await make('Hidden Home', false);
    const a = await make('Garage Strength', true);
    const b = await make('Garage Pump', true);
    const page = (await api.anonymous('GET', '/v1/public/shares?q=garage&limit=1')).json();
    expect(page.shares.map((s: { slug: string }) => s.slug)).toEqual([b.slug]);
    const next = (
      await api.anonymous('GET', `/v1/public/shares?q=GARAGE&limit=1&cursor=${page.next_cursor}`)
    ).json();
    expect(next.shares.map((s: { slug: string }) => s.slug)).toEqual([a.slug]);
    expect(next.next_cursor).toBeNull();
    const all = (await api.anonymous('GET', '/v1/public/shares?q=home')).json();
    expect(all.shares).toEqual([]);
    expect((await api.anonymous('GET', '/v1/public/shares?cursor=nonsense')).statusCode).toBe(400);
  });

  it('finds a plan whatever accents the search or the name has', async () => {
    const user = await lifterWithPlans();
    const shared = (
      await api.call(user, 'POST', '/v1/shares', {
        source: { folder_id: 'home' },
        name: 'Činky doma',
        author_name: 'Zoë Müller',
        listed: true,
      })
    ).json();
    const slugs = async (q: string) =>
      (await api.anonymous('GET', `/v1/public/shares?q=${encodeURIComponent(q)}`))
        .json()
        .shares.map((s: { slug: string }) => s.slug);
    expect(await slugs('cinky')).toContain(shared.slug);
    expect(await slugs('ČINKY')).toContain(shared.slug);
    expect(await slugs('muller zoe')).toContain(shared.slug);
    expect(await slugs('činky doma')).toContain(shared.slug);
  });

  it('renames, lists, refreshes and revokes; a revoked link is gone', async () => {
    const user = await lifterWithPlans();
    const share = (
      await api.call(user, 'POST', '/v1/shares', { source: { routine_ids: ['r2'] } })
    ).json();
    expect(share.name).toBe('Core');
    const changed = await api.call(user, 'PATCH', `/v1/shares/${share.id}`, {
      name: 'Core 10',
      author_name: '',
      listed: true,
    });
    expect(changed.json()).toMatchObject({ name: 'Core 10', author_name: null, listed: true });
    await api.call(user, 'PATCH', '/v1/routines/r2', {
      slots: [
        { exercise: 'lib.0025', sets: [{ x: 3, reps: '10' }] },
        { exercise: 'lib.0032', sets: [{ x: 2, reps: '5' }] },
      ],
    });
    const refreshed = (await api.call(user, 'POST', `/v1/shares/${share.id}/refresh`)).json();
    expect(refreshed.summary.exercises).toBe(2);
    expect(refreshed.name).toBe('Core 10');
    const read = (await api.anonymous('GET', `/v1/public/shares/${share.slug}`)).json();
    expect(read.plan.name).toBe('Core 10');
    expect((await api.call(user, 'GET', '/v1/shares')).json().shares).toHaveLength(1);
    expect((await api.call(user, 'DELETE', `/v1/shares/${share.id}`)).statusCode).toBe(204);
    expect((await api.anonymous('GET', `/v1/public/shares/${share.slug}`)).statusCode).toBe(404);
    expect((await api.call(user, 'DELETE', `/v1/shares/${share.id}`)).statusCode).toBe(404);
  });

  it('says when the source of a share is gone, and refuses sharing nothing', async () => {
    const user = await lifterWithPlans();
    const share = (
      await api.call(user, 'POST', '/v1/shares', { source: { program_id: 'p1' } })
    ).json();
    await api.call(user, 'DELETE', '/v1/programs/p1');
    const refreshed = await api.call(user, 'POST', `/v1/shares/${share.id}/refresh`);
    expect(refreshed.json().code).toBe('share_source_gone');
    const none = await api.call(user, 'POST', '/v1/shares', { source: { program_id: 'p1' } });
    expect(none.statusCode).toBe(404);
    const two = await api.call(user, 'POST', '/v1/shares', {
      source: { program_id: 'p1', folder_id: 'home' },
    });
    expect(two.json().code).toBe('invalid_share_source');
  });

  it("needs publish to share, never to list or revoke, and is not another's", async () => {
    const user = await lifterWithPlans();
    const share = (
      await api.call(user, 'POST', '/v1/shares', { source: { folder_id: 'home' } })
    ).json();
    withheld.add('publish');
    const refused = await api.call(user, 'POST', '/v1/shares', { source: { folder_id: 'home' } });
    expect(refused.statusCode).toBe(403);
    expect(refused.json()).toMatchObject({ code: 'capability_required', capability: 'publish' });
    expect((await api.call(user, 'GET', '/v1/shares')).statusCode).toBe(200);
    const stranger = await api.newUser();
    expect((await api.call(stranger, 'DELETE', `/v1/shares/${share.id}`)).statusCode).toBe(404);
    expect((await api.call(user, 'DELETE', `/v1/shares/${share.id}`)).statusCode).toBe(204);
  });

  it('keeps a coach from sharing a client plan with the client header', async () => {
    const { coach, client } = await coaching.linkedPair();
    const response = await coaching.as(coach, 'GET', '/v1/shares', undefined, client);
    expect(response.json().code).toBe('client_scope_not_allowed');
  });
});
