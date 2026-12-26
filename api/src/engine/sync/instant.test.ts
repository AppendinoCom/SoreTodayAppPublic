import { describe, expect, it } from 'vitest';
import {
  compactInstant,
  instantOf,
  later,
  nextMicrosecond,
  parseInstant,
  type Instant,
} from './instant.js';

describe('instants', () => {
  it('reads Z, offsets and the Postgres shape into one UTC shape', () => {
    expect(parseInstant('2026-12-05T10:00:00Z')).toBe('2026-12-05T10:00:00.000000Z');
    expect(parseInstant('2026-12-05T11:30:00.5+01:30')).toBe('2026-12-05T10:00:00.500000Z');
    expect(parseInstant('2026-12-05 10:00:00.123456+00')).toBe('2026-12-05T10:00:00.123456Z');
    expect(parseInstant('2026-12-05T00:30:00-01:00')).toBe('2026-12-05T01:30:00.000000Z');
  });

  it('keeps microseconds, which a Date would lose', () => {
    expect(parseInstant('2026-12-05T10:00:00.123456Z')).toBe('2026-12-05T10:00:00.123456Z');
  });

  it('refuses what is not a moment', () => {
    expect(parseInstant('2026-12-05')).toBeNull();
    expect(parseInstant('2026-02-30T10:00:00Z')).toBeNull();
    expect(parseInstant('2026-12-05T10:00:00')).toBeNull();
    expect(parseInstant('2026-12-05T10:61:00Z')).toBeNull();
  });

  it('writes moments the way the app does', () => {
    expect(compactInstant(instantOf(new Date('2026-12-05T10:00:00.120Z')))).toBe(
      '2026-12-05T10:00:00.120Z',
    );
    const micros = parseInstant('2026-12-05T10:00:00.000001Z');
    expect(micros && compactInstant(micros)).toBe('2026-12-05T10:00:00.000001Z');
  });

  it('steps a microsecond on, over a second boundary too', () => {
    const at = (text: string) => parseInstant(text) as Instant;
    expect(nextMicrosecond(at('2026-12-05T10:00:00.000001Z'))).toBe('2026-12-05T10:00:00.000002Z');
    expect(nextMicrosecond(at('2026-12-05T23:59:59.999999Z'))).toBe('2026-12-06T00:00:00.000000Z');
    expect(later(at('2026-12-05T10:00:00Z'), at('2026-12-05T09:00:00Z'))).toBe(
      '2026-12-05T10:00:00.000000Z',
    );
  });
});
