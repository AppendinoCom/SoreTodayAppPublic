/**
 * Direction of dependencies in web/src: features reach shared code (api, auth, ui, lib) and never
 * each other's internals; api and auth know nothing about UI or features.
 */
module.exports = {
  forbidden: [
    { name: 'no-circular', severity: 'error', from: {}, to: { circular: true } },
    {
      name: 'features-isolated',
      comment: 'A feature imports another only through its public page or shared modules.',
      severity: 'error',
      from: { path: '^src/features/([^/]+)/' },
      to: { path: '^src/features/([^/]+)/', pathNot: '^src/features/$1/' },
    },
    {
      name: 'shared-not-up',
      severity: 'error',
      from: { path: '^src/(api|lib|ui)/' },
      to: { path: '^src/(features|app|auth)/' },
    },
    {
      name: 'auth-not-features',
      severity: 'error',
      from: { path: '^src/auth/' },
      to: { path: '^src/(features|app)/' },
    },
    {
      name: 'hosted-behind-its-index',
      comment:
        'What only the hosted web has is reached through its one file; a public copy has another in its place.',
      severity: 'error',
      from: { pathNot: '^src/hosted/' },
      to: { path: '^src/hosted/', pathNot: '^src/hosted/index\\.tsx$' },
    },
    {
      name: 'drawings-behind-their-index',
      comment:
        'The moving pictures of exercises come through one file (src/catalog/moves/motion.ts).',
      severity: 'error',
      from: { pathNot: '^src/drawn/' },
      to: { path: '^src/drawn/', pathNot: '^src/drawn/index\\.tsx$' },
    },
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    tsConfig: { fileName: 'tsconfig.json' },
    tsPreCompilationDeps: true,
    exclude: { path: '^src/api/generated/' },
  },
};
