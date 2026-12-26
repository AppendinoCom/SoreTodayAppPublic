# 0009 – The MCP server in the process of the API

## Context

MCP has no database and no secrets, every tool is a call of the API, and without the API it does not work. As a
service of its own it added cost and a network hop, not resilience.

## Decision

1. **One process, one port.** `api/src/server-with-mcp.ts` takes the requests of MCP out before Fastify sees them. It is
   on when `PUBLIC_MCP_URL` is set.
2. **What is MCP's:** `/mcp` and `/.well-known/oauth-protected-resource` on every address. When MCP has a domain of
   its own, all of it except `/health`.
3. `/health` is always the API's.
4. **The package `mcp/` stays apart.** The tools call the same REST API with the same token, only without the network
   (`api/src/in-process-fetch.ts`), so scopes, row-level security and limits hold without exception.
   `dependency-cruiser` lets only `server-with-mcp.ts` import it.
5. Stdio stays.

## Consequences

A change in `mcp/` restarts the API too, and both share its memory. Splitting them again needs only an address of the
API and an ordinary `fetch`.
