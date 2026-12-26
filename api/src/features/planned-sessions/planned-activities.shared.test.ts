import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { withCardio } from '../../engine/cardio/planned-item.js';
import { plannedSessionDocument } from '../../model/documents.js';

type Document = Record<string, unknown>;
interface SharedCase {
  name: string;
  document: Document;
}

const file = new URL('../../../../fixtures/planned-activities.json', import.meta.url);
const { cases, built } = JSON.parse(readFileSync(file, 'utf8')) as Record<
  'cases' | 'built',
  SharedCase[]
>;

describe('a planned activity without its cardio session', () => {
  it.each(cases)('gets the one the app gives it: $name', ({ document }) => {
    const { cardio, ...left } = document;
    expect(withCardio(left)).toEqual({ ...left, ...(cardio !== undefined && { cardio }) });
  });
});

describe('a planned session built from blocks', () => {
  it.each(built)('keeps its parts and gets what goes with them: $name', ({ document }) => {
    const { cardio, ...left } = document;
    const { segments } = cardio as Document;
    delete left['minutes'];
    expect(withCardio({ ...left, cardio: { segments } })).toEqual(document);
    expect(withCardio(document)).toEqual(document);
    expect(plannedSessionDocument.parse(document)).toEqual(document);
  });

  it('is refused with a part of no length or a run of parts written once', () => {
    const cardio = { kind: 'steady', effort: 4 };
    const allows = (...segments: object[]) =>
      plannedSessionDocument.safeParse({ cardio: { segments } }).success;
    expect(allows({ seconds: 600, cardio })).toBe(true);
    expect(allows({ cardio })).toBe(false);
    expect(allows({ seconds: 600 })).toBe(false);
    expect(allows({ x: 3, seconds: 600, cardio })).toBe(false);
    expect(allows()).toBe(false);
  });
});
