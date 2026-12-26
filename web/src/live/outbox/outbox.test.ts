import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import type { LiveWorkout, SheetChange } from '../../api/types';
import { memoryStorage, workout } from '../testWorkout';
import { Outbox } from './outbox';

const log = (index: number, reps = 8): SheetChange => ({
  ...{ kind: 'log_set', exercise_id: 'bench', slot_id: 's1', type: 'working', set_index: index },
  values: { reps },
});
const remove = (index: number): SheetChange => ({
  ...{ kind: 'remove_set', exercise_id: 'bench', slot_id: 's1', type: 'working', set_index: index },
});

class Failure extends Error {
  constructor(readonly kind: 'later' | 'refused' | 'gone') {
    super(kind);
  }
}

function outboxWith(storage = memoryStorage()) {
  const sent: SheetChange[][] = [];
  const send = vi.fn<(changes: SheetChange[]) => Promise<LiveWorkout>>((changes) => {
    sent.push(changes);
    return Promise.resolve(workout([]));
  });
  let id = 0;
  const events = { onConfirmed: vi.fn(), onRefused: vi.fn(), onGone: vi.fn() };
  const outbox = new Outbox({
    ...{ key: 'changes', storage, send, ...events },
    failureOf: (error) => (error as Failure).kind,
    now: Date.now,
    newId: () => String((id += 1)),
    exclusive: async (run) => {
      await run();
      return true;
    },
  });
  return { outbox, send, sent, storage, ...events };
}

const numbers = (changes: SheetChange[]) =>
  changes.map((change) => ('set_index' in change ? change.set_index : null));

beforeEach(() => void vi.useFakeTimers({ now: Date.parse('2026-12-22T09:00:00Z') }));
afterEach(() => void vi.useRealTimers());

describe('the changes on their way to the server', () => {
  it('go at once and are forgotten when taken', async () => {
    const { outbox, sent, storage, onConfirmed } = outboxWith();
    outbox.push(log(0));
    expect(storage.length).toBe(1);
    await vi.advanceTimersByTimeAsync(0);
    expect(sent).toHaveLength(1);
    expect(sent[0]![0]).toMatchObject({ kind: 'log_set', at: '2026-12-22T09:00:00.000Z' });
    expect(outbox.snapshot()).toMatchObject({ changes: [], status: 'idle' });
    expect(storage.length).toBe(0);
    expect(onConfirmed).toHaveBeenCalledOnce();
  });

  it('wait out a lost connection and go again in order', async () => {
    const { outbox, send, sent } = outboxWith();
    send.mockRejectedValueOnce(new Failure('later'));
    outbox.push(log(0));
    await vi.advanceTimersByTimeAsync(0);
    outbox.push(log(1));
    expect(outbox.snapshot().status).toBe('retrying');
    await vi.advanceTimersByTimeAsync(2_000);
    expect(sent.flatMap(numbers)).toEqual([0, 1]);
    expect(outbox.snapshot()).toMatchObject({ changes: [], status: 'idle' });
  });

  it('survive a reload of the page', async () => {
    const { outbox, send, storage } = outboxWith();
    send.mockRejectedValue(new Failure('later'));
    outbox.push(log(0));
    outbox.push(log(1));
    await vi.advanceTimersByTimeAsync(0);
    outbox.stop();
    const again = outboxWith(storage);
    expect(numbers(again.outbox.snapshot().changes.map((each) => each.change))).toEqual([0, 1]);
    again.outbox.start();
    await vi.advanceTimersByTimeAsync(0);
    expect(again.sent.flatMap(numbers)).toEqual([0, 1]);
  });

  it('drop the one the server refuses and keep the rest', async () => {
    const { outbox, send, onRefused } = outboxWith();
    const taken: number[] = [];
    send.mockImplementation((changes) => {
      if (changes.some((change) => 'set_index' in change && change.set_index === 1))
        return Promise.reject(new Failure('refused'));
      taken.push(...(numbers(changes) as number[]));
      return Promise.resolve(workout([]));
    });
    outbox.push(remove(0), { holdMs: 10 });
    outbox.push(log(1));
    outbox.push(log(2));
    await vi.advanceTimersByTimeAsync(20);
    expect(taken).toEqual([0, 2]);
    expect(onRefused).toHaveBeenCalledExactlyOnceWith(
      expect.objectContaining({ set_index: 1 }),
      expect.anything(),
    );
    expect(outbox.snapshot().changes).toEqual([]);
  });

  it('are given up once the workout is gone', async () => {
    const { outbox, send, onGone } = outboxWith();
    send.mockRejectedValueOnce(new Failure('gone'));
    outbox.push(log(0));
    await vi.advanceTimersByTimeAsync(0);
    expect(outbox.snapshot().changes).toEqual([]);
    expect(onGone).toHaveBeenCalledOnce();
  });

  it('can be taken back while held, and what came after waits behind them', async () => {
    const { outbox, sent } = outboxWith();
    const id = outbox.push(remove(0), { holdMs: 5_000 });
    outbox.push(log(1));
    await vi.advanceTimersByTimeAsync(1_000);
    expect(sent).toEqual([]);
    expect(outbox.takeBack(id)).toBe(true);
    await vi.advanceTimersByTimeAsync(0);
    expect(sent.map(numbers)).toEqual([[1]]);
    expect(outbox.takeBack(id)).toBe(false);
  });

  it('go without waiting when the workout is finished', async () => {
    const { outbox, sent } = outboxWith();
    outbox.push(remove(0), { holdMs: 5_000 });
    await outbox.drain();
    expect(sent.map(numbers)).toEqual([[0]]);
  });

  it('say so when they cannot be brought to the server before finishing', async () => {
    const { outbox, send } = outboxWith();
    send.mockRejectedValue(new Failure('later'));
    outbox.push(log(0));
    await expect(outbox.drain()).rejects.toThrow('later');
    expect(outbox.snapshot().changes).toHaveLength(1);
    outbox.stop();
  });

  it('correct a set not sent yet instead of logging it twice', async () => {
    const { outbox, send, sent } = outboxWith();
    send.mockRejectedValueOnce(new Failure('later'));
    outbox.push(log(0, 8));
    await vi.advanceTimersByTimeAsync(0);
    outbox.push(log(0, 9));
    await vi.advanceTimersByTimeAsync(2_000);
    expect(sent.flat()).toEqual([expect.objectContaining({ values: { reps: 9 } })]);
  });
});
