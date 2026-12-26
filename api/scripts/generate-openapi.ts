import { mkdir, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { buildApp } from '../src/app.js';
import { pruneUnreferencedSchemas } from '../src/openapi/prune-schemas.js';
import { createTestConfig } from '../src/testing/test-config.js';

const outputPath = resolve(dirname(fileURLToPath(import.meta.url)), '../openapi/openapi.json');

const app = await buildApp(createTestConfig());
await app.ready();
await mkdir(dirname(outputPath), { recursive: true });
await writeFile(
  outputPath,
  `${JSON.stringify(pruneUnreferencedSchemas(app.swagger()), null, 2)}\n`,
);
await app.close();
console.log(`OpenAPI written to ${outputPath}`);
