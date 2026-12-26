import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
const clients: Client[] = [];

beforeAll(async () => {
  under = await startApiUnderTest();
});
afterAll(async () => {
  await Promise.all(clients.map((client) => client.close()));
  await under.api.close();
});

async function connect(key: string): Promise<Client> {
  const context = contextFor({ apiUrl: 'http://api.test', fetch: under.fetch }, key);
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  const client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
  clients.push(client);
  return client;
}

async function call(client: Client, name: string, args: Record<string, unknown> = {}) {
  const result = await client.callTool({ name, arguments: args });
  if (result.isError === true) throw new Error(JSON.stringify(result.content));
  return result.structuredContent as Record<string, unknown>;
}

async function expectedError(client: Client, name: string, args: Record<string, unknown>) {
  const result = await client.callTool({ name, arguments: args });
  expect(result.isError, JSON.stringify(result.content)).toBe(true);
  return JSON.stringify(result.content);
}

describe('coaching through MCP', () => {
  it('links a client by member id, manages their plan with client_id, and ends the link', async () => {
    const coach = await under.lifter();
    const clientLifter = await under.lifter();
    const coachMcp = await connect(coach.writeKey);
    const clientMcp = await connect(clientLifter.writeKey);

    const profile = await call(coachMcp, 'get_coach_profile');
    expect(profile['member_id']).toMatch(/^[A-HJ-NP-Z2-9]{8}$/);
    await call(coachMcp, 'update_coach_profile', { display_name: 'Coach A' });
    await call(clientMcp, 'update_coach_profile', { display_name: 'Client B' });
    const clientProfile = await call(clientMcp, 'get_coach_profile');
    expect(clientProfile['display_name']).toBe('Client B');

    const requested = await call(coachMcp, 'request_coaching', {
      member_id: clientProfile['member_id'],
    });
    expect(requested).toMatchObject({
      status: 'pending',
      client: { user_id: clientLifter.userId },
    });
    const relationshipId = requested['id'] as string;

    const pending = await call(clientMcp, 'list_coach_relationships', {
      role: 'client',
      status: 'pending',
    });
    expect(pending['relationships']).toEqual([
      expect.objectContaining({ id: relationshipId, status: 'pending' }),
    ]);
    await call(clientMcp, 'accept_coach_request', { relationship_id: relationshipId });
    const notes = await call(coachMcp, 'list_coach_notifications', { unread_only: true });
    expect(notes['notifications']).toEqual([
      expect.objectContaining({
        kind: 'client_joined',
        payload: expect.objectContaining({ client_user_id: clientLifter.userId }),
      }),
    ]);
    expect(
      (await call(coachMcp, 'list_coach_relationships', { status: 'active' }))['relationships'],
    ).toEqual([expect.objectContaining({ id: relationshipId, status: 'active' })]);

    // Coach writes a plan in the client's account; the client sees it and cannot change it.
    const routine = await call(coachMcp, 'create_routine', {
      client_id: clientLifter.userId,
      name: 'Coach Push',
      slots: [{ exercise: 'lib.bench-press', sets: [{ x: 3, reps: '8', rir: 2 }] }],
    });
    expect(routine).toMatchObject({ name: 'Coach Push' });
    const clientRoutines = await under.api.call(clientLifter.userId, 'GET', '/v1/routines');
    expect((clientRoutines.json() as { routines: { name: string }[] }).routines[0]?.name).toBe(
      'Coach Push',
    );
    expect((await call(coachMcp, 'list_routines'))['routines']).toEqual([]);
    const planned = await call(coachMcp, 'plan_session', {
      client_id: clientLifter.userId,
      day: '2026-12-21',
      kind: 'strength',
      title: 'Coach day',
    });
    expect(planned).toMatchObject({ day: '2026-12-21', kind: 'strength' });
    const refused = await expectedError(clientMcp, 'create_routine', { name: 'My own plan' });
    expect(refused).toContain('managed_by_coach');

    // A lifter without a coaching link cannot use client_id.
    const stranger = await under.lifter();
    const strangerMcp = await connect(stranger.writeKey);
    expect(
      await expectedError(strangerMcp, 'list_workouts', { client_id: clientLifter.userId }),
    ).toContain('not_your_client');

    await call(coachMcp, 'end_coaching', { relationship_id: relationshipId });
    expect(
      await expectedError(coachMcp, 'list_workouts', { client_id: clientLifter.userId }),
    ).toContain('not_your_client');
    expect(await call(clientMcp, 'create_routine', { name: 'My own plan again' })).toMatchObject({
      name: 'My own plan again',
    });
  });

  it('creates an invite link, lets a fresh lifter preview and accept it, then revokes another', async () => {
    const coach = await under.lifter();
    const coachMcp = await connect(coach.writeKey);
    const made = await call(coachMcp, 'create_coach_invite', {
      email: 'new@example.com',
      expires_in_days: 7,
    });
    expect(made).toMatchObject({
      status: 'pending',
      email: 'new@example.com',
      url: `https://app.soretoday.test/invite/${String(made['token'])}`,
    });

    const fresh = await under.lifter();
    const freshMcp = await connect(fresh.writeKey);
    const preview = await call(freshMcp, 'preview_coach_invite', { token: made['token'] });
    expect(preview).toMatchObject({
      coach: { user_id: coach.userId, display_name: null },
      already_connected: false,
    });
    const accepted = await call(freshMcp, 'accept_coach_invite', { token: made['token'] });
    expect(accepted).toMatchObject({
      already_connected: false,
      relationship: { status: 'active', initiated_by: 'invite', client: { user_id: fresh.userId } },
    });
    const joined = await call(coachMcp, 'list_coach_notifications', { unread_only: true });
    expect(joined['notifications']).toEqual([
      expect.objectContaining({
        kind: 'client_joined',
        payload: expect.objectContaining({ client_user_id: fresh.userId, invite_id: made['id'] }),
      }),
    ]);

    const second = await call(coachMcp, 'create_coach_invite', {});
    expect(await call(coachMcp, 'list_coach_invites')).toMatchObject({
      invites: [
        expect.objectContaining({ id: second['id'], status: 'pending' }),
        expect.objectContaining({ id: made['id'], status: 'accepted' }),
      ],
    });
    expect(await call(coachMcp, 'revoke_coach_invite', { invite_id: second['id'] })).toEqual({
      revoked: second['id'],
    });
    expect(
      await expectedError(freshMcp, 'preview_coach_invite', { token: second['token'] }),
    ).toContain('invite_revoked');
    const marked = await call(coachMcp, 'mark_coach_notifications_read', {});
    expect(marked).toEqual({ unread_count: 0 });
  });
});
