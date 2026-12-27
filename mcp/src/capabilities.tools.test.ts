import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { afterAll, beforeAll, describe, expect, it } from 'vitest';
import { contextFor, createSoreTodayServer } from './server.js';
import { startApiUnderTest, type ApiUnderTest } from './testing/api-bridge.js';

const NAMES = ['sync', 'api', 'coach', 'coach_api', 'publish'] as const;
/** The open mode of the API, but without what a test puts here. */
const withheld = new Set<string>();
/** What the server says to a refused account, when it says more. */
let refusal: { message: string; helpUrl: string } | undefined;

let under: ApiUnderTest;
let client: Client;

beforeAll(async () => {
  under = await startApiUnderTest({
    dependencies: {
      capabilities: {
        mode: 'open',
        refusal: () => refusal,
        of: async () =>
          NAMES.map((name) =>
            withheld.has(name)
              ? { name, granted: false, source: null, until: null }
              : { name, granted: true, source: 'instance' as const, until: null },
          ),
      },
    },
  });
  const { writeKey } = await under.lifter();
  const context = contextFor({ apiUrl: 'http://api.test', fetch: under.fetch }, writeKey);
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
});
afterAll(async () => {
  await client.close();
  await under.api.close();
});

describe('capabilities through MCP', () => {
  it('reads them from the server', async () => {
    const result = await client.callTool({ name: 'get_account_capabilities', arguments: {} });
    expect(result.isError).not.toBe(true);
    expect(result.structuredContent).toMatchObject({
      mode: 'open',
      capabilities: NAMES.map((name) => ({ name, granted: true, source: 'instance' })),
    });
  });

  it('says plainly when the account may not use the API, instead of an error code', async () => {
    withheld.add('api');
    try {
      const result = await client.callTool({ name: 'list_workouts', arguments: {} });
      expect(result.isError).toBe(true);
      expect(result.content).toEqual([
        {
          type: 'text',
          text: 'This account may not use the API on this server, so MCP tools do not work for it. The data stays in the app.',
        },
      ]);
    } finally {
      withheld.clear();
    }
  });

  it('passes on the server’s own sentence with its address, when it has one', async () => {
    withheld.add('api');
    refusal = { message: 'This needs a plan.', helpUrl: 'https://web.example.com/membership' };
    try {
      const result = await client.callTool({ name: 'list_workouts', arguments: {} });
      expect(result.isError).toBe(true);
      expect(result.content).toEqual([
        { type: 'text', text: 'This needs a plan. https://web.example.com/membership' },
      ]);
    } finally {
      withheld.clear();
      refusal = undefined;
    }
  });
});
