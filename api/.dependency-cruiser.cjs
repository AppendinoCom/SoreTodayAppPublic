/**
 * Direction of dependencies in api/src (docs/ENGINEERING_STANDARDS.md §2):
 * routes -> services -> repositories; engine and model are pure; nothing imports from testing.
 */
module.exports = {
  forbidden: [
    {
      name: 'no-circular',
      severity: 'error',
      from: {},
      to: { circular: true },
    },
    {
      name: 'engine-is-pure',
      comment: 'The engine has no I/O: no database, HTTP, features, model or Node built-ins.',
      severity: 'error',
      from: { path: '^src/engine/' },
      to: {
        path: [
          '^src/(db|features|plugins|model|testing)/',
          'node_modules/(fastify|kysely|pg|zod|jose)/',
        ],
        dependencyTypes: ['local', 'npm', 'core'],
      },
    },
    {
      name: 'engine-no-node',
      severity: 'error',
      from: { path: '^src/engine/' },
      to: { dependencyTypes: ['core'] },
    },
    {
      name: 'model-is-pure',
      comment: 'Schemas of the contract: zod and the engine only.',
      severity: 'error',
      from: { path: '^src/model/' },
      to: { path: '^src/(db|features|plugins|testing)/' },
    },
    {
      name: 'services-not-to-routes',
      severity: 'error',
      from: { path: '\\.service\\.ts$' },
      to: { path: '\\.routes\\.ts$' },
    },
    {
      name: 'repositories-not-up',
      severity: 'error',
      from: { path: '\\.repository\\.ts$' },
      to: { path: '\\.(service|routes)\\.ts$' },
    },
    {
      name: 'feature-boundaries',
      comment: 'A feature reaches another one only through the composition root.',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/', pathNot: '\\.test\\.ts$' },
      to: { path: '^src/features/([^/]+)/', pathNot: ['^src/features/$1/', '^src/features/auth/'] },
    },
    {
      name: 'mcp-only-beside-the-api',
      comment: 'MCP is a client of the API that shares its process; the API does not know it.',
      severity: 'error',
      from: { path: '^src/', pathNot: '^src/server-with-mcp(\\.test)?\\.ts$' },
      to: { path: '(^|/)mcp/(src|dist)/|@soretoday/mcp' },
    },
    {
      name: 'hosted-behind-its-index',
      comment: 'Public code knows the hosted part by its seam only (src/hosting/hosted-part.ts).',
      severity: 'error',
      from: { path: '^src/', pathNot: '^src/hosted/' },
      to: { path: '^src/hosted/', pathNot: '^src/hosted/index\\.ts$' },
    },
    {
      name: 'hosted-from-the-composition-root',
      comment: 'Only what puts the server together asks for the hosted part.',
      severity: 'error',
      from: { path: '^src/', pathNot: ['^src/hosted/', '^src/composition\\.ts$'] },
      to: { path: '^src/hosted/' },
    },
    {
      name: 'no-testing-in-production',
      severity: 'error',
      from: { path: '^src/', pathNot: ['\\.test\\.ts$', '^src/(hosted/)?testing/'] },
      to: { path: '^src/(hosted/)?testing/' },
    },
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    tsConfig: { fileName: 'tsconfig.json' },
    tsPreCompilationDeps: true,
    exclude: { path: '^src/db/generated/' },
  },
};
