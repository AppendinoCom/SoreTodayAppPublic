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

async function linked() {
  const coach = await under.lifter();
  const client = await under.lifter();
  const coachMcp = await connect(coach.writeKey);
  const clientMcp = await connect(client.writeKey);
  const { member_id } = await call(clientMcp, 'get_coach_profile');
  const requested = await call(coachMcp, 'request_coaching', { member_id });
  await call(clientMcp, 'accept_coach_request', { relationship_id: requested['id'] });
  return { coachMcp, clientMcp, clientId: client.userId };
}

describe('a coach’s notes and overview through MCP', () => {
  it('writes a day note the client reads and marks read', async () => {
    const { coachMcp, clientMcp, clientId } = await linked();
    const written = await call(coachMcp, 'write_day_note', {
      client_id: clientId,
      day: '2026-12-21',
      body: 'RIR 2 on every set today.',
    });
    const own = await call(clientMcp, 'list_day_notes', { from: '2026-12-21', to: '2026-12-21' });
    expect(own['notes']).toMatchObject([{ id: written['id'], read_at: null }]);
    await call(clientMcp, 'mark_day_note_read', { id: written['id'] });
    const seen = await call(coachMcp, 'list_day_notes', {
      client_id: clientId,
      from: '2026-12-21',
      to: '2026-12-21',
    });
    expect((seen['notes'] as { read_at: string | null }[])[0]?.read_at).not.toBeNull();
  });

  it('shows every client in the overview and keeps private notes', async () => {
    const { coachMcp, clientId } = await linked();
    const overview = await call(coachMcp, 'get_coach_overview');
    expect(overview['clients']).toMatchObject([{ client: { user_id: clientId } }]);
    await call(coachMcp, 'write_private_client_note', {
      client_user_id: clientId,
      body: 'Knee fine on box squats.',
    });
    const notes = await call(coachMcp, 'list_private_client_notes', { client_user_id: clientId });
    expect(notes['notes']).toMatchObject([{ body: 'Knee fine on box squats.' }]);
  });
});
