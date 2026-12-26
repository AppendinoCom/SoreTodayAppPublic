# 0008 – Connecting assistants by signing in

## Context

Assistants connect to an MCP server with OAuth 2.1, as the MCP specification says. A key pasted into a
configuration is a poor substitute and most of them do not take one.

## Decision

1. **Roles.** The API is the authorization server (`PUBLIC_API_URL`), the web portal asks for consent (`/authorize`),
   the MCP server is the protected resource (`PUBLIC_MCP_URL`). A person knows only the address of the MCP server;
   the client finds the rest by RFC 9728 and RFC 8414.
2. **Our own small server**, not the one of Supabase, whose token would be a full session including deleting the
   account.
3. **Registration stores nothing.** The `client_id` holds the name and the return addresses, so nobody can fill the
   database with registrations. Documents from foreign addresses are not fetched. Nobody checked the name, so the
   consent page always shows the address the person returns to.
4. **Tokens are random and stored as hashes.** A code lasts five minutes and works once; using it twice closes what it
   opened. Access lasts an hour. A refresh token lasts 180 days from its last use and changes with every use.
5. **Scopes** `read` and `write`; the person may allow less than was asked. A connected app never makes keys, connects
   other apps or deletes the account.
6. **MCP checks every token** with `GET /v1/access` and remembers a good answer for a minute, because a client renews
   its token only after an HTTP 401 for the whole request.
7. **API keys stay** for the REST API and for stdio.
8. **A server without** `PUBLIC_API_URL`, `PUBLIC_WEB_URL` or `PUBLIC_MCP_URL` has no such sign-in, and
   `mcp_sign_in` in `/v1/instance` says so.
9. **The consent page cannot be framed** (`X-Frame-Options: DENY`, `frame-ancestors 'none'`). Whoever serves the web
   has to send those headers.
