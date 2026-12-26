# api

The Sore Today server: Fastify, Zod (validation and OpenAPI), Kysely on Postgres. How sync and access work:
[docs/SYNC_AND_API.md](../docs/SYNC_AND_API.md).

```
src/
├── server.ts             the entry
├── server-with-mcp.ts    the API and the MCP server on one port
├── app.ts                builds the Fastify app, does not listen
├── composition*.ts       puts services together, by area
├── config.ts             the environment, checked at start
├── engine/               pure rules without I/O: sync, statistics, plans, progression
├── model/                Zod schemas of rows, documents and answers (the contract)
├── db/                   Kysely, the scope of a user (row-level security), generated types
├── library/              the app's exercise library and ready-made plans, read at start
├── plugins/              errors, sign-in, scopes, limits, capabilities
├── features/             routes → service → repository, one folder each
├── hosting/, hosted/     the seam for a part of its own a server may add; empty here
└── testing/              Postgres in the test process
openapi/openapi.json      the generated contract
```

```bash
corepack pnpm --filter @soretoday/api dev               # API on :3000, MCP on :3000/mcp
corepack pnpm --filter @soretoday/api test              # no Docker, no network
corepack pnpm --filter @soretoday/api openapi:generate  # after a change of a schema
corepack pnpm --filter @soretoday/api db:codegen        # after a migration
```
