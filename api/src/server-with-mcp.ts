import { createServer, type IncomingMessage } from 'node:http';
import { createHostedMcp, type HostedMcp } from '@soretoday/mcp';
import type { FastifyInstance, FastifyServerFactory } from 'fastify';
import { buildApp, type AppDependencies } from './app.js';
import type { Config } from './config.js';
import { inProcessFetch } from './in-process-fetch.js';

/** What only the MCP server answers, whatever address it is asked on. */
const MCP_PATH = /^\/(mcp|\.well-known\/oauth-protected-resource(\/.*)?)$/;

const hostnameOf = (address: string): string => new URL(address).hostname;

/** The host that is there for MCP alone; null when it shares one with the API (a local stack). */
function mcpOnlyHost(config: Pick<Config, 'oauth'>): string | null {
  if (config.oauth === null) return null;
  const host = hostnameOf(config.oauth.resource);
  return host === hostnameOf(config.oauth.issuer) ? null : host;
}

/**
 * Tells the requests of the MCP server from those of the API, which share one port. `/health` is the
 * API's on every host: Render checks the service on whichever of its domains it picks.
 */
export function mcpRequests(
  config: Pick<Config, 'oauth'>,
): (request: Pick<IncomingMessage, 'url' | 'headers'>) => boolean {
  const ownHost = mcpOnlyHost(config);
  return ({ url, headers }) => {
    const path = (url ?? '/').split('?')[0] ?? '/';
    if (MCP_PATH.test(path)) return true;
    if (ownHost === null || path === '/health') return false;
    return (headers.host ?? '').replace(/:\d+$/, '').toLowerCase() === ownHost;
  };
}

/** Fastify's own server, with the MCP requests taken out before Fastify sees them. */
function serverFactory(config: Config, mcp: HostedMcp): FastifyServerFactory {
  const isMcp = mcpRequests(config);
  return (api, options) => {
    const server = createServer((request, response) => {
      if (isMcp(request)) void mcp.handle(request, response);
      else api(request, response);
    });
    // Fastify sets these only on a server it makes itself.
    server.keepAliveTimeout = options['keepAliveTimeout'] as number;
    server.requestTimeout = options['requestTimeout'] as number;
    return server;
  };
}

/**
 * The API and, when PUBLIC_MCP_URL says where it is, the MCP server in one process
 * (docs/adr/0009-mcp-in-the-api-process.md). The tools still reach the data only through the
 * public API; the calls just skip the network.
 */
export async function buildServer(
  config: Config,
  dependencies: AppDependencies = {},
): Promise<FastifyInstance> {
  if (config.instance.mcpUrl === null) return buildApp(config, dependencies);
  const mcp = createHostedMcp(
    {
      apiUrl: 'http://api.internal',
      fetch: inProcessFetch(() => app),
      publicUrl: config.oauth?.resource,
      issuer: config.oauth?.issuer,
      webUrl: config.webUrl,
    },
    (error) => app.log.error({ err: error }, 'MCP request failed'),
  );
  const app: FastifyInstance = await buildApp(config, {
    ...dependencies,
    serverFactory: serverFactory(config, mcp),
  });
  app.addHook('onClose', () => mcp.close());
  return app;
}
