import { describe, expect, it } from 'vitest';
import type { ShareCard } from './shareCard';
import { bestText, factsOf, moreText, rowText, shareFileName } from './shareText';

const metric = { weight: 'kg', distance: 'km' } as const;
const row = { exerciseId: 'a', sets: 1, isWarmup: false, best: null, records: [] };
const card: ShareCard = {
  ...{ volume: 2008, meters: 5000, bodyWeight: null, recordCount: 3, rows: [], more: 0 },
};

describe('the words of a shared image', () => {
  it('say the best set of any kind of exercise', () => {
    expect(bestText({ kind: 'weighted', weight: 92.5, reps: 8 }, metric)).toBe('92.5 kg × 8');
    expect(bestText({ kind: 'reps', reps: 12 }, metric)).toBe('12 reps');
    expect(bestText({ kind: 'timed', seconds: 75 }, metric)).toBe('1:15');
    expect(bestText({ kind: 'label', label: 'Red', reps: 15 }, metric)).toBe('Red × 15');
    const run = { kind: 'cardio', seconds: 1530, meters: 5000 } as const;
    expect(bestText(run, metric)).toBe('5 km · 25:30 · 5:06 /km');
    expect(bestText({ ...run, meters: 0 }, metric)).toBe('25:30');
  });

  it('name the records before the sets', () => {
    expect(rowText(row)).toBe('1 set');
    expect(rowText({ ...row, sets: 2, isWarmup: true })).toBe('2 warm-ups');
    expect(rowText({ ...row, records: ['oneRepMax', 'weight'] })).toBe('Heaviest, Est. 1RM');
    expect(moreText(1)).toBe('+1 more exercise');
  });

  it('leave out what is hidden or was not done', () => {
    const texts = (shown: ShareCard) => factsOf(shown, 3840, metric).map(({ value }) => value);
    expect(texts(card)).toEqual(['1 h 04 min', '2,008 kg', '5 km', '3']);
    expect(texts({ ...card, volume: null, meters: null })).toEqual(['1 h 04 min', '3']);
  });

  it('name the file by the day and the shape', () => {
    expect(shareFileName('2026-12-08T12:00:00.000Z', 'story')).toBe(
      'sore-today-2026-12-08-story.png',
    );
  });
});
