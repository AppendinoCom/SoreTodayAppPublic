import { describe, expect, it } from 'vitest';
import { pruneUnreferencedSchemas } from './prune-schemas.js';

const ref = (name: string) => ({ $ref: `#/components/schemas/${name}` });

describe('pruneUnreferencedSchemas', () => {
  it('keeps schemas reachable from paths, also transitively, and drops the rest', () => {
    const spec = {
      paths: { '/a': { get: { responses: { 200: ref('A') } } } },
      components: {
        schemas: {
          A: { properties: { b: ref('B') } },
          B: {},
          AInput: { properties: { b: ref('B') } },
        },
      },
    };
    expect(Object.keys(pruneUnreferencedSchemas(spec).components.schemas)).toEqual(['A', 'B']);
  });

  it('lists them by name, whatever order their modules were imported in', () => {
    const schemas = { B: {}, C: {}, A: {} };
    const spec = { paths: { '/a': [ref('C'), ref('A'), ref('B')] }, components: { schemas } };
    expect(Object.keys(pruneUnreferencedSchemas(spec).components.schemas)).toEqual(['A', 'B', 'C']);
  });

  it('handles reference cycles and specs without components', () => {
    const cyclic = {
      paths: { '/a': ref('A') },
      components: { schemas: { A: ref('B'), B: ref('A') } },
    };
    expect(Object.keys(pruneUnreferencedSchemas(cyclic).components.schemas)).toEqual(['A', 'B']);
    expect(pruneUnreferencedSchemas({ paths: {} })).toEqual({ paths: {} });
  });
});
