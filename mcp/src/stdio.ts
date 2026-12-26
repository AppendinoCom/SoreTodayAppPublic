#!/usr/bin/env node
/**
 * Local MCP server over stdio, for desktop clients that start it as a process. Needs
 * SORETODAY_API_URL and SORETODAY_API_KEY in the environment; logs go to stderr only.
 */
import { serveStdio } from '@modelcontextprotocol/server/stdio';
import { contextFor, createSoreTodayServer } from './server.js';
import { apiUrlFrom } from './settings.js';

const apiKey = process.env['SORETODAY_API_KEY'];
if (apiKey === undefined || apiKey === '') {
  process.stderr.write('Set SORETODAY_API_KEY to an API key made on the web (stk_…)\n');
  process.exit(1);
}
const context = contextFor({ apiUrl: apiUrlFrom(process.env) }, apiKey);
serveStdio(() => createSoreTodayServer(context), {
  onerror: (error) => process.stderr.write(`${error.message}\n`),
});
