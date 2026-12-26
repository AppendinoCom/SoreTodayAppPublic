import { defineConfig } from 'vitest/config';

export default defineConfig({
  // @soretoday/mcp from its source, so the tests need no build of it.
  ssr: { resolve: { conditions: ['@soretoday/source'] } },
  test: {
    include: ['src/**/*.test.ts'],
    // Every suite that needs a database starts its own in-process Postgres (PGlite).
    testTimeout: 30_000,
    hookTimeout: 60_000,
    coverage: {
      provider: 'v8',
      include: ['src/engine/**', 'src/features/**/*.service.ts'],
      exclude: ['**/*.test.ts'],
      // docs/ENGINEERING_STANDARDS.md §4: engine and services at least 80 % of lines.
      thresholds: { lines: 80 },
    },
  },
});
