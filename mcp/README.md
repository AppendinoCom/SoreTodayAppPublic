# mcp

The MCP server. It runs inside the API over HTTP and as a program of its own over stdio, and reaches data only
through the public API. Tools, signing in and connecting a client: [docs/MCP.md](../docs/MCP.md).

```
src/
├── hosted.ts          what the API takes: the HTTP entry
├── http-handler.ts    Streamable HTTP without sessions; 401 with the address of the sign-in
├── stdio.ts           the entry for desktop clients
├── access.ts          asks the API whether an access is good, remembers it for a minute
├── api-client.ts      calls the REST API
├── compact.ts         shortens answers for a model
├── server.ts          the server and its instructions
└── tools/             the tools by topic
```

```bash
corepack pnpm --filter @soretoday/mcp test
cp mcp/.env.example mcp/.env                  # SORETODAY_API_URL and SORETODAY_API_KEY
corepack pnpm --filter @soretoday/mcp stdio
```
