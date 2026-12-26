import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { weekKindOf } from '../../engine/plan/week-kind.js';

/** The cases the app and the MCP server read too (`fixtures/week-kind.json`); the app is the reference. */
const { cases } = JSON.parse(
  readFileSync(new URL('../../../../fixtures/week-kind.json', import.meta.url), 'utf8'),
) as { cases: { week: Record<string, unknown>; kind: string }[] };

describe('week kind on the shared cases', () => {
  it.each(cases)('$week is $kind', ({ week, kind }) => {
    expect(weekKindOf(week)).toBe(kind);
  });
});
