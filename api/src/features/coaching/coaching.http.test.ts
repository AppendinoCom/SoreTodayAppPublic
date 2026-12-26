import { createHash } from 'node:crypto';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { coachingClient, type Relationship } from '../../testing/coaching-client.js';
import { startTestApi, type TestApi } from '../../testing/http-harness.js';

let api: TestApi;
let clock = Date.parse('2026-12-18T09:00:00Z');
const nextClock = () => new Date(clock++);
const { profileOf, linkedPair } = coachingClient(() => api);

beforeAll(async () => {
  api = await startTestApi({ now: nextClock });
});
afterAll(() => api.close());

describe('coaching profile and member ids', () => {
  it('gives every lifter a stable shareable member id and a display name', async () => {
    const user = await api.newUser();
    const first = await profileOf(user);
    expect(first.member_id).toMatch(/^[A-HJ-NP-Z2-9]{8}$/);
    expect(first.display_name).toBeNull();
    expect(first.coach).toBeNull();
    expect((await profileOf(user)).member_id).toBe(first.member_id);
    const changed = await api.call(user, 'PATCH', '/v1/coach/profile', {
      display_name: '  Robin  ',
    });
    expect(changed.json()).toMatchObject({ display_name: 'Robin' });
  });
});

describe('coaching requests by member id', () => {
  it('sends a request, notifies the client, accepts, and notifies the coach', async () => {
    const coach = await api.newUser();
    const client = await api.newUser();
    const coachProfile = await profileOf(coach);
    const clientProfile = await profileOf(client);
    const formatted = `${clientProfile.member_id.slice(0, 4).toLowerCase()}-${clientProfile.member_id.slice(4).toLowerCase()}`;
    const requested = await api.call(coach, 'POST', '/v1/coach/relationships/request', {
      member_id: formatted,
    });
    expect(requested.statusCode, requested.body).toBe(201);
    const relationship = requested.json() as Relationship;
    expect(relationship).toMatchObject({
      status: 'pending',
      initiated_by: 'coach',
      coach: { user_id: coach, member_id: coachProfile.member_id },
      client: { user_id: client, member_id: clientProfile.member_id },
    });

    const pendingNotes = (await api.call(client, 'GET', '/v1/coach/notifications')).json() as {
      notifications: { kind: string }[];
      unread_count: number;
    };
    expect(pendingNotes.unread_count).toBe(1);
    expect(pendingNotes.notifications[0]?.kind).toBe('coach_request');

    // The coach may not accept their own request.
    expect(
      (await api.call(coach, 'POST', `/v1/coach/relationships/${relationship.id}/accept`))
        .statusCode,
    ).toBe(404);
    const accepted = await api.call(
      client,
      'POST',
      `/v1/coach/relationships/${relationship.id}/accept`,
    );
    expect(accepted.statusCode, accepted.body).toBe(200);
    expect(accepted.json()).toMatchObject({ status: 'active' });
    expect((await profileOf(client)).coach).toMatchObject({
      user_id: coach,
      relationship_id: relationship.id,
    });

    const joined = (
      await api.call(coach, 'GET', '/v1/coach/notifications?unread_only=true')
    ).json() as {
      notifications: { kind: string; payload: Record<string, unknown> }[];
      unread_count: number;
    };
    expect(joined.unread_count).toBeGreaterThanOrEqual(1);
    expect(joined.notifications[0]).toMatchObject({
      kind: 'client_joined',
      payload: { relationship_id: relationship.id, client_user_id: client },
    });
    const read = await api.call(coach, 'POST', '/v1/coach/notifications/read', {});
    expect(read.json()).toEqual({ unread_count: 0 });
  });

  it('refuses self, unknown, duplicate and already managed requests; a client can decline', async () => {
    const coach = await api.newUser();
    const client = await api.newUser();
    const other = await api.newUser();
    const coachProfile = await profileOf(coach);
    const clientProfile = await profileOf(client);
    const own = await api.call(coach, 'POST', '/v1/coach/relationships/request', {
      member_id: coachProfile.member_id,
    });
    expect(own.json()).toMatchObject({ code: 'own_member_id' });
    expect(
      (
        await api.call(coach, 'POST', '/v1/coach/relationships/request', {
          member_id: 'ZZZZZZZZ',
        })
      ).statusCode,
    ).toBe(404);
    expect(
      (
        await api.call(coach, 'POST', '/v1/coach/relationships/request', {
          member_id: 'not-an-id',
        })
      ).json(),
    ).toMatchObject({ code: 'invalid_member_id' });

    const pending = (
      await api.call(coach, 'POST', '/v1/coach/relationships/request', {
        member_id: clientProfile.member_id,
      })
    ).json() as Relationship;
    const duplicate = await api.call(coach, 'POST', '/v1/coach/relationships/request', {
      member_id: clientProfile.member_id,
    });
    expect(duplicate.json()).toMatchObject({ code: 'request_exists' });

    const declined = await api.call(
      client,
      'POST',
      `/v1/coach/relationships/${pending.id}/decline`,
    );
    expect(declined.json()).toMatchObject({ status: 'declined' });
    const declinedNote = (await api.call(coach, 'GET', '/v1/coach/notifications')).json() as {
      notifications: { kind: string }[];
    };
    expect(declinedNote.notifications[0]?.kind).toBe('request_declined');

    const again = await api.call(coach, 'POST', '/v1/coach/relationships/request', {
      member_id: clientProfile.member_id,
    });
    expect(again.statusCode, again.body).toBe(201);
    await api.call(client, 'POST', `/v1/coach/relationships/${again.json().id}/accept`);
    const busy = await api.call(other, 'POST', '/v1/coach/relationships/request', {
      member_id: clientProfile.member_id,
    });
    expect(busy.json()).toMatchObject({ code: 'client_already_managed' });
    const cycle = await api.call(client, 'POST', '/v1/coach/relationships/request', {
      member_id: coachProfile.member_id,
    });
    expect(cycle.statusCode).toBe(409);
    expect(cycle.json()).toMatchObject({ code: 'coaching_cycle' });
  });
});

describe('coaching invite links', () => {
  it('lets a new lifter confirm the invite after signing in, then notifies the coach', async () => {
    const coach = await api.newUser();
    await api.call(coach, 'PATCH', '/v1/coach/profile', { display_name: 'Coach A' });
    const created = await api.call(coach, 'POST', '/v1/coach/invites', {
      email: 'New.Client@Example.com',
      expires_in_days: 7,
    });
    expect(created.statusCode, created.body).toBe(201);
    const invite = created.json() as {
      id: string;
      token: string;
      url: string;
      email: string;
      status: string;
    };
    expect(invite.token).toMatch(/^sti_/);
    expect(invite.url).toBe(`https://app.soretoday.test/invite/${invite.token}`);
    expect(invite.email).toBe('new.client@example.com');
    const stored = await api.db
      .selectFrom('coach_invites')
      .selectAll()
      .where('id', '=', invite.id)
      .executeTakeFirstOrThrow();
    expect(stored.token_hash).toBe(createHash('sha256').update(invite.token).digest('hex'));
    expect(JSON.stringify(stored)).not.toContain(invite.token);
    expect(
      ((await api.call(coach, 'GET', '/v1/coach/invites')).json() as { invites: unknown[] })
        .invites,
    ).toEqual([expect.objectContaining({ id: invite.id, status: 'pending', email: invite.email })]);

    const fresh = await api.newUser();
    const preview = await api.call(fresh, 'POST', '/v1/coach/invites/preview', {
      token: invite.token,
    });
    expect(preview.statusCode, preview.body).toBe(200);
    expect(preview.json()).toMatchObject({
      coach: { user_id: coach, display_name: 'Coach A' },
      already_connected: false,
    });
    const accepted = await api.call(fresh, 'POST', '/v1/coach/invites/accept', {
      token: invite.token,
    });
    expect(accepted.statusCode, accepted.body).toBe(200);
    expect(accepted.json()).toMatchObject({
      already_connected: false,
      relationship: { status: 'active', initiated_by: 'invite', client: { user_id: fresh } },
    });
    const joined = (
      await api.call(coach, 'GET', '/v1/coach/notifications?unread_only=true')
    ).json() as { notifications: { kind: string; payload: Record<string, unknown> }[] };
    expect(joined.notifications[0]).toMatchObject({
      kind: 'client_joined',
      payload: { client_user_id: fresh, invite_id: invite.id },
    });
    expect(
      (await api.call(fresh, 'POST', '/v1/coach/invites/preview', { token: invite.token })).json(),
    ).toMatchObject({ code: 'invite_used' });
    expect(
      (
        await api.call(await api.newUser(), 'POST', '/v1/coach/invites/accept', {
          token: invite.token,
        })
      ).json(),
    ).toMatchObject({ code: 'invite_used' });
  });

  it('keeps a lifter who already has a coach from joining another coach by invite', async () => {
    const { client } = await linkedPair();
    const second = await api.newUser();
    const made = (await api.call(second, 'POST', '/v1/coach/invites', {})).json() as {
      token: string;
    };
    const preview = await api.call(client, 'POST', '/v1/coach/invites/preview', {
      token: made.token,
    });
    expect(preview.statusCode).toBe(409);
    expect(preview.json()).toMatchObject({ code: 'client_already_managed' });
    const accepted = await api.call(client, 'POST', '/v1/coach/invites/accept', {
      token: made.token,
    });
    expect(accepted.statusCode).toBe(409);
    expect(accepted.json()).toMatchObject({ code: 'client_already_managed' });
    const active = await api.db
      .selectFrom('coaching_relationships')
      .select('coach_user_id')
      .where('client_user_id', '=', client)
      .where('status', '=', 'active')
      .execute();
    expect(active).toHaveLength(1);
  });

  it('expires and revokes invite links and keeps them per coach', async () => {
    const coach = await api.newUser();
    const other = await api.newUser();
    const made = (
      await api.call(coach, 'POST', '/v1/coach/invites', { expires_in_days: 1 })
    ).json() as { id: string; token: string };
    const fresh = await api.newUser();
    clock += 2 * 24 * 60 * 60 * 1000;
    const expired = await api.call(fresh, 'POST', '/v1/coach/invites/preview', {
      token: made.token,
    });
    expect(expired.statusCode).toBe(410);
    expect(expired.json()).toMatchObject({ code: 'invite_expired' });

    const live = (
      await api.call(coach, 'POST', '/v1/coach/invites', { expires_in_days: 7 })
    ).json() as { id: string; token: string };
    expect((await api.call(other, 'DELETE', `/v1/coach/invites/${live.id}`)).statusCode).toBe(404);
    expect((await api.call(coach, 'DELETE', `/v1/coach/invites/${live.id}`)).statusCode).toBe(204);
    const revoked = await api.call(fresh, 'POST', '/v1/coach/invites/preview', {
      token: live.token,
    });
    expect(revoked.statusCode).toBe(410);
    expect(revoked.json()).toMatchObject({ code: 'invite_revoked' });
  });
});
