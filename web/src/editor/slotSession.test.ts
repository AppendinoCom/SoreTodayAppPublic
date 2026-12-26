import { describe, expect, it } from 'vitest';
import { slotWithSession } from '../cardio/blocks';
import { sessionText } from '../cardio/slotText';
import type { CardioSession } from '../cardio/types';
import { workingText } from './cells';
import type { SlotDocument } from './model';
import { describeSets } from './sets';
import { requestOf } from './slotRequest';
import { lastAnswers } from './useLateEdits';

const interval = (kind: string, seconds: number) => ({ seconds, cardio: { kind, block: 1 } });
const sprints = {
  warmups: [{ seconds: 300, cardio: { kind: 'warmup', effort: 2, zoneTo: 2 } }],
  sets: [
    interval('work', 20),
    interval('recovery', 40),
    interval('work', 20),
    { seconds: 180, cardio: { kind: 'cooldown', effort: 2 } },
  ],
};
const slot: SlotDocument = { id: 's', exercise: 'lib.cardio-bike', input: 'distance', ...sprints };

describe('a cardio exercise in the editor', () => {
  it('reads as how long it takes and its rounds', () => {
    expect(workingText(slot)).toBe('9:20 · 2 × 0:20 / 0:40');
    expect(describeSets(slot)).toBe('9:20 · 2 × 0:20 / 0:40');
    expect(sessionText([{ meters: 5000, cardio: { kind: 'steady' } }])).toBe('5.00 km');
    expect(sessionText([{ meters: 400, cardio: { kind: 'work', block: 1 } }])).toBe(
      '400 m · 1 × 400 m',
    );
  });

  it('keeps plain sets by time or distance as they were written', () => {
    const plain = { id: 's', input: 'distance', sets: [{ x: 2, seconds: 600 }] };
    expect(workingText(plain)).toBe('2 × 10:00');
    // One just added has a set the phone starts without a target.
    expect(workingText({ id: 's', input: 'distance', sets: [{}] })).toBe('No target yet');
  });

  it('starts empty where the row says there is no target yet', () => {
    const added = { id: 's', input: 'distance', sets: [{}] };
    expect(requestOf(added)).toEqual({ blocks: [] });
    expect(requestOf({ id: 's', input: 'distance' })).toEqual({ blocks: [] });
    const timed = { ...added, sets: [{ x: 2, seconds: 600 }] };
    expect(requestOf(timed)).toEqual({ slot: { sets: [{ x: 2, seconds: 600 }] } });
    const aimed = { ...added, sets: [{ cardio: { kind: 'steady', effort: 4 } }] };
    expect(requestOf(aimed)).toEqual({ slot: { sets: aimed.sets } });
  });

  it('takes a built session in place of every set it had, and nothing else', () => {
    const lift = {
      ...{ id: 's', input: 'distance', note: 'Seat 4', superset: 'A', weeks: [2] },
      ...{ warmups: [{ reps: '10' }], sets: [{ reps: '8' }], extensions: [{ type: 'drop' }] },
    };
    const built = slotWithSession(lift, { sets: sprints } as unknown as CardioSession);
    expect(built).toEqual({
      ...{ id: 's', input: 'distance', note: 'Seat 4', superset: 'A', weeks: [2] },
      ...sprints,
    });
  });
});

describe('answers that come late', () => {
  const later = () => {
    let settle!: (value: string) => void;
    let fail!: (error: Error) => void;
    const promise = new Promise<string>((resolve, reject) => {
      settle = resolve;
      fail = reject;
    });
    return { promise, settle, fail };
  };

  it('count only for the last question about an exercise', async () => {
    const used: string[] = [];
    const ask = lastAnswers();
    const [first, second, other] = [later(), later(), later()];
    const all = [
      ask('a', first.promise, (text) => used.push(text)),
      ask('a', second.promise, (text) => used.push(text)),
      ask('b', other.promise, (text) => used.push(text)),
    ];
    second.settle('second');
    first.settle('first');
    other.settle('other');
    await Promise.all(all);
    expect(used).toEqual(['second', 'other']);
  });

  it('leave the plan alone when there is none', async () => {
    const used: string[] = [];
    const { promise, fail } = later();
    const asked = lastAnswers()('a', promise, (text) => used.push(text));
    fail(new Error('offline'));
    await asked;
    expect(used).toEqual([]);
  });
});
