/* global console */
// Generates web/src/api/generated/schema.d.ts from the API's OpenAPI contract.
// The API's Zod-derived document has a few `__shared#/$defs/...` refs (JSON values) that
// openapi-typescript cannot resolve; those are JSON values, so they are replaced with `true`
// (any JSON) in the temporary copy handed to the generator.
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import openapiTS, { astToString } from 'openapi-typescript';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const source = resolve(root, 'api/openapi/openapi.json');
const output = resolve(root, 'web/src/api/generated/schema.d.ts');

const raw = await readFile(source, 'utf8');
const cleaned = raw.replaceAll(
  /"\$ref": "#\/components\/schemas\/__shared#\/\$defs\/schema\d+"/g,
  '"description": "Any JSON value"',
);
const document = JSON.parse(cleaned);
const ast = await openapiTS(document);
await mkdir(dirname(output), { recursive: true });
await writeFile(output, astToString(ast));
console.log(`Wrote ${output}`);
