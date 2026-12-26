import { describe, expect, it, vi } from 'vitest';
import type { CatalogExercise, LiveWorkout, SheetChange } from '../../api/types';
import type { LiveStore } from '../../live/liveStores';
import { Outbox } from '../../live/outbox/outbox';
import { TypedSets } from '../../live/outbox/typedSets';
import { withPending } from '../../live/projection';
import { RestClock } from '../../live/rest/restTimer';
import { addableType, sectionsOf, setAfter } from '../../live/sets/sections';
import { exercise, line, loggedAs, memoryStorage, values, workout } from '../../live/testWorkout';
import { currentLine } from '../../live/types';
import { Training } from './training';

const units = { weight: 'kg', distance: 'km', effort: 'rir', weightStep: 'usual' } as const;

/** A workout trained with no server: the changes stay on their way and show at once. */
function train(start: LiveWorkout) {
  const storage = memoryStorage();
  let id = 0;
  const outbox = new Outbox({
    ...{ key: 'c', storage, now: Date.now, newId: () => `c${(id += 1)}` },
    ...{ send: () => new Promise(() => undefined), failureOf: () => 'later' as const },
    ...{ onConfirmed: vi.fn(), onRefused: vi.fn(), onGone: vi.fn() },
    exclusive: () => new Promise(() => undefined),
  });
  const store: LiveStore = { outbox, typed: new TypedSets(storage, 't') };
  const rest = new RestClock({
    ...{ storage, key: 'r', tab: 'a', now: Date.now },
    onTaken: (_, origin, seconds) =>
      outbox.push({ kind: 'rest_taken', ...origin, seconds } as SheetChange),
  });
  const now = () => withPending(start, outbox.snapshot().changes);
  const undo: Array<() => void> = [];
  const training = new Training({
    ...{ store, rest, newId: () => `new${(id += 1)}` },
    view: () => ({ workout: now(), units, timerEnabled: true }),
    onAnew: vi.fn(),
    onRemoved: (_, back) => undo.push(back),
  });
  const kinds = () => outbox.snapshot().changes.map(({ change }) => change.kind);
  return { training, store, rest, now, undo, kinds };
}

const last = values({ weight: 80, reps: 8 });
const bench = () =>
  exercise('bench', [
    line('working', 0, { suggested: last, planned: { reps: '8', rest: 120 } }),
    line('working', 1, { planned: { reps: '8', rest: 120 } }),
  ]);

describe('training', () => {
  it('logs a set, starts its rest, and the next set ends it', () => {
    const { training, rest, now, kinds } = train(workout([bench()]));
    const [first] = now().exercises;
    expect(training.tick(first!, first!.lines[0]!)).toEqual({ open: null });
    expect(now().exercises[0]!.lines[0]!.logged).toMatchObject(last);
    expect(rest.timer()).toMatchObject({ exerciseName: 'bench', kind: 'set' });
    const [again] = now().exercises;
    training.type(again!, again!.lines[1]!, { load: '80', count: '7' });
    training.tick(again!, again!.lines[1]!);
    expect(kinds()).toEqual(['log_set', 'rest_taken', 'log_set']);
    expect(now()).toMatchObject({ done_sets: 2, total_sets: 2 });
  });

  it('logs nothing from an empty set', () => {
    const { training, now, kinds } = train(workout([bench()]));
    const [first] = now().exercises;
    expect(training.tick(first!, first!.lines[1]!)).toBeNull();
    expect(kinds()).toEqual([]);
  });

  it('keeps the values of a set taken back in its fields', () => {
    const { training, store, now } = train(workout([bench()]));
    const [first] = now().exercises;
    training.tick(first!, first!.lines[0]!);
    const [done] = now().exercises;
    training.untick(done!, done!.lines[0]!);
    expect(now().done_sets).toBe(0);
    expect(store.typed.snapshot()).toEqual({
      'slot-bench/bench|working|0': { load: '80', count: '8' },
    });
  });

  it('duplicates a set with its values and brings a removed one back', () => {
    const { training, store, now, undo } = train(workout([bench()]));
    const [first] = now().exercises;
    training.tick(first!, first!.lines[0]!);
    const [done] = now().exercises;
    training.addSet(done!, 'working', done!.lines[0]);
    expect(store.typed.snapshot()['slot-bench/bench|working|2']).toEqual({
      ...{ load: '80', count: '8' },
    });
    const [three] = now().exercises;
    training.removeSet(three!, three!.lines[1]!);
    expect(now().exercises[0]!.lines.map((each) => each.set_index)).toEqual([0, 2]);
    undo[0]!();
    expect(now().exercises[0]!.lines.map((each) => each.set_index)).toEqual([0, 1, 2]);
  });

  it('completes an exercise with the sets that are filled in, and only one begun', () => {
    const { training, now, kinds } = train(workout([bench()]));
    const [first] = now().exercises;
    expect(training.canComplete(first!)).toBe(false);
    training.type(first!, first!.lines[0]!, { load: '70' });
    expect(training.canComplete(first!)).toBe(true);
    training.complete(first!);
    expect(kinds()).toEqual(['log_set', 'complete_exercise']);
    expect(now()).toMatchObject({ done_sets: 1, total_sets: 1 });
  });

  it('starts the whole workout over: nothing logged, typed, skipped, added or resting', () => {
    const extra = exercise('extra', [line('working', 0, { extra: true })], {
      ...{ slot_id: null, slot: null },
    });
    const { training, now, store, rest } = train(workout([bench(), extra], { is_free: false }));
    const [first] = now().exercises;
    training.tick(first!, first!.lines[0]!);
    training.type(first!, first!.lines[1]!, { load: '85' });
    training.skip(first!);
    training.startOver();
    expect(now()).toMatchObject({ done_sets: 0, total_sets: 2, exercises: [{ skipped: false }] });
    expect(now().exercises).toHaveLength(1);
    expect(store.typed.snapshot()).toEqual({});
    expect(rest.timer()).toBeNull();
  });

  it('adds an exercise with a plan of its own to a free workout, once beside a program', () => {
    const fly = { id: 'fly', name: 'Fly', equipment: [], primary_muscles: [] };
    const picked = fly as unknown as CatalogExercise;
    const free = train(workout([bench()]));
    const key = free.training.addExercise(picked);
    expect(key).toMatch(/^new\d+\/fly$/);
    expect(free.now().exercises[1]).toMatchObject({ name: 'Fly', slot_id: key.split('/')[0] });
    const program = train(workout([bench()], { is_free: false }));
    expect(program.training.addExercise(picked)).toBe('/fly');
    expect(program.training.addExercise(picked)).toBe('/fly');
    expect(program.kinds()).toEqual(['add_exercise']);
  });
});

describe('going on after a set', () => {
  it('goes to the next open set, then to the next exercise with one', () => {
    const [a, b] = [bench(), exercise('row', [line('working', 0)])];
    expect(setAfter([a, b], a, a.lines[0]!)?.line.set_index).toBe(1);
    const done = { ...a, lines: a.lines.map((l) => ({ ...l, logged: loggedAs('working', 0) })) };
    expect(setAfter([done, b], done, done.lines[1]!)?.exercise.key).toBe(b.key);
    expect(setAfter([b, done], done, done.lines[1]!)?.exercise.key).toBe(b.key);
    expect(setAfter([done], done, done.lines[1]!)).toBeNull();
  });

  it('leaves a warm-up behind that was passed over', () => {
    const logged = loggedAs('working', 0);
    const lines = [line('warmup', 0), line('working', 0, { logged }), line('working', 1)];
    const at = exercise('bench', lines);
    expect(currentLine(at)).toBe(lines[2]);
    const next = exercise('row', [line('warmup', 0)]);
    expect(setAfter([at, next], at, lines[2]!)?.line).toBe(next.lines[0]);
    expect(currentLine(exercise('bench', [lines[0]!, lines[1]!]))).toBeUndefined();
  });
});

describe('adding sets', () => {
  const free = { is_free: true };
  const day = { is_free: false };
  const working = (of: ReturnType<typeof bench>) => sectionsOf(of.lines)[0]!;

  it("is always open in the lifter's own workout, by the setting in a program", () => {
    expect(addableType(bench(), working(bench()), free, false)).toBe('working');
    expect(addableType(bench(), working(bench()), day, false)).toBeNull();
    expect(addableType(bench(), working(bench()), day, true)).toBe('working');
    const added = exercise('fly', [line('working', 0)], { slot_id: null });
    expect(addableType(added, working(added), day, false)).toBe('working');
  });

  it('follows the plan for myo-reps', () => {
    const myo = exercise('fly', [
      line('myoRep', 0, { planned: { type: 'myoRep', allowExtraSets: true } }),
    ]);
    expect(addableType(myo, working(myo), day, false)).toBe('myoRep');
  });
});
