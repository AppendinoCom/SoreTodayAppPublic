import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { openApiDocument } from '../../../../scripts/openapi';
import { curlOf } from '../snippets';
import { endpointGroups, searchEndpoints, type Endpoint, type OpenApiDocument } from './openapi';
import { exampleOf, fieldRows, typeText, type FieldRow } from './schemaView';

/** The document the API really generates: the reference has to read all of it. */
const file = new URL('../../../../../api/openapi/openapi.json', import.meta.url);
const document = JSON.parse(
  openApiDocument(readFileSync(file, 'utf8'), 'https://api.example.com/'),
) as OpenApiDocument & { servers: { url: string }[] };
const schemas = document.components?.schemas ?? {};
const groups = endpointGroups(document);
const all = groups.flatMap((group) => group.endpoints);
const call = (method: string, path: string): Endpoint => {
  const found = all.find((one) => one.method === method && one.path === path);
  if (!found) throw new Error(`No ${method} ${path}`);
  return found;
};

describe('the API reference', () => {
  it('names every group and leaves out what no key may call', () => {
    for (const { id, label } of groups) expect(label, id).not.toBe(id);
    expect(all.length).toBeGreaterThan(150);
    expect(all.some(({ path }) => /api-keys|oauth|\/v1\/account/.test(path))).toBe(false);
  });

  it('says where the calls go', () => {
    expect(document.servers).toEqual([{ url: 'https://api.example.com' }]);
  });

  it('writes a request and an answer for every call', () => {
    for (const endpoint of all) {
      expect(curlOf(endpoint, 'https://api', schemas), endpoint.id).toContain(endpoint.path);
      const { schema } = endpoint.answer;
      if (schema) expect(() => JSON.stringify(exampleOf(schema, schemas))).not.toThrow();
    }
  });

  it('finds calls by method, path, words and group', () => {
    const paths = (text: string) =>
      searchEndpoints(groups, text).flatMap((group) =>
        group.endpoints.map((one) => `${one.method} ${one.path}`),
      );
    expect(paths('post body-weights')).toEqual(['POST /v1/body-weights']);
    expect(paths('nothing like it')).toEqual([]);
    expect(paths(' ')).toHaveLength(all.length);
  });

  it('shows a call as it is really made', () => {
    expect(curlOf(call('POST', '/v1/body-weights'), 'https://api', schemas)).toBe(
      `curl -X POST "https://api/v1/body-weights" \\
  -H "Authorization: Bearer $SORETODAY_API_KEY" \\
  -H "Content-Type: application/json" \\
  -d '{
  "day": "2026-12-05",
  "kilograms": 1
}'`,
    );
  });
});

describe('a schema in the reference', () => {
  const named = {
    Set: { type: 'object', properties: { reps: { type: 'integer' } }, required: ['reps'] },
    Tree: { type: 'object', properties: { below: { $ref: '#/components/schemas/Tree' } } },
  };
  const workout = {
    type: 'object',
    required: ['sets'],
    properties: {
      sets: { type: 'array', items: { $ref: '#/components/schemas/Set' } },
      note: { anyOf: [{ type: 'string' }, { type: 'null' }], description: 'Yours' },
    },
  };

  it('lists its fields with those inside it', () => {
    expect(fieldRows(workout, named)).toEqual<FieldRow[]>([
      { path: 'sets', type: 'object[]', isRequired: true, description: null },
      { path: 'sets[].reps', type: 'integer', isRequired: true, description: null },
      { path: 'note', type: 'string | null', isRequired: false, description: 'Yours' },
    ]);
  });

  it('has an example, of a request only what is needed', () => {
    expect(exampleOf(workout, named)).toEqual({ sets: [{ reps: 1 }], note: 'string' });
    expect(exampleOf(workout, named, true)).toEqual({ sets: [{ reps: 1 }] });
  });

  it('ends one that holds itself', () => {
    expect(exampleOf({ $ref: '#/components/schemas/Tree' }, named)).toEqual({ below: {} });
  });

  it('writes choices as words', () => {
    expect(typeText({ enum: ['kg', 'lb'] }, named)).toBe('kg | lb');
    expect(typeText({ type: 'array', items: { enum: ['read', 'write'] } }, named)).toBe(
      '(read | write)[]',
    );
  });
});
