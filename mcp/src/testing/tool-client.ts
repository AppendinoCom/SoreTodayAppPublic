import { Client, InMemoryTransport } from '@modelcontextprotocol/client';
import { contextFor, createSoreTodayServer } from '../server.js';
import type { ApiUnderTest } from './api-bridge.js';

export type Answer = Record<string, unknown>;

export interface ToolClient {
  /** Calls a tool and gives its structured answer; an error of the tool is thrown. */
  call(name: string, args?: Answer): Promise<Answer>;
  close(): Promise<void>;
}

/** An assistant connected to the tools as the owner of `token`. */
export async function toolClient(
  under: ApiUnderTest,
  token: string,
  now?: () => Date,
): Promise<ToolClient> {
  const context = contextFor(
    { apiUrl: 'http://api.test', fetch: under.fetch, ...(now && { now }) },
    token,
  );
  const [clientSide, serverSide] = InMemoryTransport.createLinkedPair();
  await createSoreTodayServer(context).connect(serverSide);
  const client = new Client({ name: 'test-client', version: '1.0.0' });
  await client.connect(clientSide);
  return {
    async call(name, args = {}) {
      const result = await client.callTool({ name, arguments: args });
      if (result.isError === true) throw new Error(JSON.stringify(result.content));
      return result.structuredContent as Answer;
    },
    close: () => client.close(),
  };
}
