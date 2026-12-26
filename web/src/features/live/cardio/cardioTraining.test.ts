import { describe, expect, it, vi } from 'vitest';
import type { LiveWorkout } from '../../../api/types';
import { PartClocks } from '../../../live/cardio/partClocks';
import { sessionOf } from '../../../live/cardio/session';
import { Outbox } from '../../../live/outbox/outbox';
import { TypedSets } from '../../../live/outbox/typedSets';
import { withPending } from '../../../live/projection';
import { exercise, line, memoryStorage, workout } from '../../../live/testWorkout';
import { CardioTraining } from './cardioTraining';

const part = (seconds: number | null, meters: number | null = null) => ({
  ...{ kind: 'work' as const, seconds, meters, estimated_seconds: seconds ?? 120 },
  ...{ effort: 8, zone_from: 4, zone_to: 4, pace: null, incline: null },
  ...{ round: null, block: { at: 1, of: 1 } },
});

const row = () =>
  exercise(
    'row',
    [0, 1, 2].map((at) => line('working', at, { planned: { seconds: 60 } })),
    {
      input_mode: 'distance',
      guide: { parts: [part(60), part(null, 400), part(60)], run_walk: false, goal: null },
    },
  );

function train(start: LiveWorkout) {
  const storage = memoryStorage();
  const time = { now: Date.parse('2026-12-22T18:00:00.000Z') };
  let id = 0;
  const outbox = new Outbox({
    ...{ key: 'c', storage, now: () => time.now, newId: () => `c${(id += 1)}` },
    ...{ send: () => new Promise(() => undefined), failureOf: () => 'later' as const },
    ...{ onConfirmed: vi.fn(), onRefused: vi.fn(), onGone: vi.fn() },
    exclusive: () => new Promise(() => undefined),
  });
  const store = { outbox, typed: new TypedSets(storage, 't') };
  const clocks = new PartClocks({ storage, key: 'k', now: () => time.now });
  const now = () => withPending(start, outbox.snapshot().changes);
  const onRemoved = vi.fn<(what: string, undo: () => void) => void>();
  const cardio = new CardioTraining({ store, clocks, workout: now, onRemoved });
  const at = () => {
    const [first] = now().exercises;
    return [first!, sessionOf(first!)!] as const;
  };
  const logged = () => now().exercises[0]!.lines.map((each) => each.logged);
  const count = () => outbox.snapshot().changes.length;
  return { cardio, time, now, at, logged, count, onRemoved };
}

describe('cardio while training', () => {
  it('logs each part once as it ends, by its time or by hand', () => {
    const { cardio, time, at, logged, count } = train(workout([row()]));
    const [first, session] = at();
    cardio.press(first, session, 'start');
    time.now += 61_000;
    cardio.look(first, session);
    // The page is not drawn again yet: looking twice logs nothing twice.
    cardio.look(first, session);
    expect(count()).toBe(1);
    expect(logged()).toMatchObject([{ seconds: 60, meters: null }, null, null]);
    time.now += 99_000;
    cardio.press(...at(), 'next');
    expect(logged()[1]).toMatchObject({ seconds: 100, meters: 400 });
  });

  it('saves an early end as it was typed and completes the exercise', () => {
    const { cardio, time, now, at, logged } = train(workout([row()]));
    cardio.press(...at(), 'start');
    time.now += 60_000;
    cardio.look(...at());
    time.now += 40_000;
    cardio.press(...at(), 'pause');
    cardio.save(...at(), { seconds: 100, meters: 500, details: { hr: 151 } });
    expect(logged()).toMatchObject([
      { seconds: 60, cardio: { hr: 151 } },
      { seconds: 40, meters: 400 },
      null,
    ]);
    expect(now().exercises[0]!.completed_at).not.toBeNull();
    cardio.correct(now().exercises[0]!, { seconds: 100, meters: 500, details: { hr: null } });
    expect(logged()[0]).toMatchObject({ meters: 100, cardio: null });
  });

  it('corrects one part, and leaves a deleted one out of the session to its end', () => {
    const { cardio, time, now, at, logged } = train(workout([row()]));
    cardio.press(...at(), 'start');
    time.now += 60_000;
    cardio.look(...at());
    time.now += 100_000;
    cardio.press(...at(), 'next');
    const [first] = at();
    cardio.correctPart(first, first.lines[1]!, { seconds: 95, meters: 410, details: { hr: 160 } });
    expect(logged()).toMatchObject([{ seconds: 60 }, { seconds: 95, meters: 410 }, null]);

    cardio.removePart(at()[0], at()[0].lines[0]!);
    cardio.look(...at());
    expect(logged()[0]).toBeNull();
    time.now += 60_000;
    cardio.look(...at());
    // Its last part ended: it is complete with the two that were kept.
    expect(logged()).toMatchObject([null, { seconds: 95 }, { seconds: 60 }]);
    expect(now().exercises[0]!.completed_at).not.toBeNull();
    cardio.correct(now().exercises[0]!, { seconds: 310, meters: 900, details: {} });
    expect(logged().map((set) => set?.seconds)).toEqual([undefined, 190, 120]);
  });

  it('ends early without the part that was deleted', () => {
    const { cardio, time, at, logged } = train(workout([row()]));
    cardio.press(...at(), 'start');
    time.now += 60_000;
    cardio.look(...at());
    cardio.removePart(at()[0], at()[0].lines[0]!);
    time.now += 40_000;
    cardio.save(...at(), { seconds: 40, meters: null, details: {} });
    expect(logged()).toMatchObject([null, { seconds: 40 }, null]);
  });

  it('brings a deleted part back, and begins anew once all are gone', () => {
    const { cardio, now, at, logged, onRemoved } = train(workout([row()]));
    cardio.save(...at(), { seconds: 480, meters: null, details: {} });
    const remove = (index: number) => {
      const [only] = now().exercises;
      cardio.removePart(only!, only!.lines[index]!);
    };
    remove(1);
    expect(logged().map((set) => set?.seconds)).toEqual([120, undefined, 120]);
    expect(now().exercises[0]!.completed_at).not.toBeNull();
    onRemoved.mock.lastCall![1]();
    expect(logged().map((set) => set?.seconds)).toEqual([120, 240, 120]);
    expect(now().exercises[0]!.completed_at).toBeNull();
    for (const index of [0, 1, 2]) remove(index);
    expect(now().exercises[0]!.completed_at).toBeNull();
    expect(cardio.clockOf(...at()).startedAt).toBeNull();
  });

  it('is entered by hand without the clock, every part of it', () => {
    const { cardio, at, logged } = train(workout([row()]));
    cardio.save(...at(), { seconds: 480, meters: null, details: {} });
    expect(logged().map((set) => set?.seconds)).toEqual([120, 240, 120]);
    expect(cardio.isRunning()).toBe(false);
  });

  it('ends what still runs with the workout, plain cardio in the set it is at', () => {
    const plain = exercise('bike', [line('working', 0)], { input_mode: 'distance' });
    const { cardio, time, at, logged } = train(workout([plain]));
    cardio.press(...at(), 'start');
    expect(cardio.isRunning()).toBe(true);
    time.now += 600_000;
    cardio.endAll(time.now);
    expect(logged()).toMatchObject([{ seconds: 600, meters: null }]);
  });
});
