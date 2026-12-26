import type { IncomingMessage, ServerResponse } from 'node:http';
import { toNodeHandler } from '@modelcontextprotocol/node';
import { createMcpHttp, type HttpSettings } from './http-handler.js';

export type { HttpSettings } from './http-handler.js';

/** The hosted endpoint for a Node HTTP server that somebody else runs (api/src/server-with-mcp.ts). */
export interface HostedMcp {
  handle(request: IncomingMessage, response: ServerResponse): Promise<void>;
  close(): Promise<void>;
}

export function createHostedMcp(
  settings: HttpSettings,
  onError: (error: Error) => void,
): HostedMcp {
  const mcp = createMcpHttp(settings);
  const handler = toNodeHandler(mcp, { onerror: onError });
  return {
    handle: (request, response) => handler(request, response),
    close: () => mcp.close(),
  };
}
