import { defineConfig } from 'vitest/config';

export default defineConfig({
  test: {
    include: ['src/**/*.test.ts'],
    // The tests run the real API over an in-process Postgres (PGlite), as api/ does.
    testTimeout: 60_000,
    hookTimeout: 120_000,
    coverage: {
      provider: 'v8',
      include: ['src/**/*.ts'],
      exclude: ['**/*.test.ts', 'src/testing/**', 'src/hosted.ts', 'src/stdio.ts'],
      thresholds: { lines: 80 },
    },
  },
});
