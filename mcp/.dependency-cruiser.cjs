/**
 * Direction of dependencies in mcp/src (docs/ENGINEERING_STANDARDS.md §2): entry points
 * (hosted.ts, stdio.ts) -> server -> tools -> api-client. The MCP server reaches the data only
 * through the public API; the API's code is for tests only.
 */
module.exports = {
  forbidden: [
    { name: 'no-circular', severity: 'error', from: {}, to: { circular: true } },
    {
      name: 'tools-not-up',
      comment: 'Tools know the API client, not the server or the transports.',
      severity: 'error',
      from: { path: '^src/tools/' },
      to: { path: '^src/(server|hosted|http-handler|stdio)\\.ts$' },
    },
    {
      name: 'no-entry-imports',
      severity: 'error',
      from: {},
      to: { path: '^src/(hosted|stdio)\\.ts$' },
    },
    {
      name: 'api-only-in-tests',
      comment: 'Production code talks to the API over HTTP, never imports it.',
      severity: 'error',
      from: { path: '^src/', pathNot: ['\\.test\\.ts$', '^src/testing/'] },
      to: { path: '(^|/)api/src/|^src/testing/' },
    },
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    tsConfig: { fileName: 'tsconfig.json' },
    tsPreCompilationDeps: true,
  },
};
