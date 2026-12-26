import { describe, expect, it } from 'vitest';
import { programData } from './rows.js';

const program = (weeks: unknown) =>
  programData.safeParse({
    name: 'Block',
    document: { id: 'p', name: 'Block', days: [{ id: 'd1', name: 'Upper' }], weeks },
  });

describe('the weeks of a program document', () => {
  it('keep their kind and every other field as they come', () => {
    const weeks = [
      { label: 'Intro Week', kind: 'intro', note: 'Easy', future: { x: 1 } },
      { label: 'Week 2', patches: { 'd1.1': { sets: [] } }, order: {}, dayNames: {} },
      { label: 'Block 2 - Deload Week', kind: 'deload' },
      { label: 'Deload, but not really', kind: 'normal' },
    ];
    const parsed = program(weeks);
    expect(parsed.success).toBe(true);
    expect(parsed.data?.document['weeks']).toEqual(weeks);
  });

  it('still take a document without kinds unchanged', () => {
    const weeks = [{}, { label: 'Week 2' }, { label: null, note: null }];
    expect(program(weeks).data?.document['weeks']).toEqual(weeks);
    expect(program(undefined).success).toBe(true);
  });

  it('refuse a kind that is not normal, intro or deload', () => {
    expect(program([{ label: 'Week 1', kind: 'taper' }]).success).toBe(false);
    expect(program([{ kind: 'Deload' }]).success).toBe(false);
  });
});
