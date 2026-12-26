import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

let under: ApiUnderTest;
let client: Client;

beforeAll(async () => {
  under = await startApiUnderTest();
  const { writeKey } = await under.lifter();
  const context = contextFor(
    { apiUrl: 'http://api.test', fetch: under.fetch, now: () => new Date('2026-12-21T08:00:00Z') },
    writeKey,
  );
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
});
afterAll(async () => {
  await client.close();
  await under.api.close();
});

async function call(name: string, args: Record<string, unknown> = {}) {
  const result = await client.callTool({ name, arguments: args });
  if (result.isError === true) throw new Error(JSON.stringify(result.content));
  return result.structuredContent as Record<string, unknown>;
}

describe('sharing tools', () => {
  it('shares a routine on a link, lists it, adds it and revokes it', async () => {
    const routine = await call('create_routine', {
      name: 'Garage Push',
      slots: [{ exercise: 'lib.0025', sets: [{ x: 3, reps: '8' }] }],
    });
    const share = await call('create_share', {
      routine_ids: [routine['id']],
      author_name: 'Pat',
      listed: true,
    });
    expect(share).toMatchObject({ kind: 'routines', name: 'Garage Push', author_name: 'Pat' });
    expect(share['url']).toMatch(/\/p\/[a-z2-9]{10}$/);
    const listed = await call('list_shares');
    expect(listed['shares']).toHaveLength(1);
    const added = await call('add_shared_plan', { link: share['url'] });
    expect(added).toMatchObject({ routines: 1, folders: 0 });
    const revoked = await call('revoke_share', { share_id: share['share_id'] });
    expect(revoked).toEqual({ revoked: share['share_id'] });
    expect((await call('list_shares'))['shares']).toEqual([]);
    const gone = await client.callTool({
      name: 'add_shared_plan',
      arguments: { link: share['url'] },
    });
    expect(gone.isError).toBe(true);
  });
});
