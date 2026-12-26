import { describe, expect, it } from 'vitest';
import { withPending } from './projection';
import { swappedExercise } from './planProjection';
import { exercise, line, loggedAs, tipOf, values, workout } from './testWorkout';

const SLOT = { id: 's', exercise: 'bench', sets: [{ x: 2, reps: '8' }] };
const bench = (logged = false) =>
  exercise(
    'bench',
    [
      line('working', 0, {
        planned: { reps: '8' },
        ...(logged && { logged: loggedAs('working', 0) }),
      }),
      line('working', 1, { planned: { reps: '8' } }),
    ],
    { slot_id: 's', slot: SLOT },
  );
const press = { id: 'press', name: 'Press', equipment: ['dumbbell'], primary_muscles: ['Chest'] };

const swapped = (start: ReturnType<typeof bench>, lasting = false) => {
  const change = {
    kind: 'swap_exercise',
    exercise_id: 'bench',
    slot_id: 's',
    to: 'press',
    lasting,
  };
  const added = swappedExercise(start, press, lasting);
  return withPending(workout([start]), [{ id: '1', change: change as never, added }]).exercises;
};
const texts = (exercises: ReturnType<typeof swapped>) =>
  exercises.map((each) => [
    each.key,
    each.lines.map((l) => `${l.extra ? '+' : ''}${l.type}${l.set_index}${l.logged ? '*' : ''}`),
  ]);

describe('a swap shown before the server has it', () => {
  it('takes the slot with its planned sets', () => {
    const [first, ...others] = swapped(bench());
    expect(others).toEqual([]);
    expect(first).toMatchObject({ key: 's/press', name: 'Press', swapped: true, slot: SLOT });
    expect(first!.lines.map((each) => each.planned?.reps)).toEqual(['8', '8']);
  });

  it('asks for the sets still to do, and leaves what was done before after it', () => {
    expect(texts(swapped(bench(true)))).toEqual([
      ['s/press', ['working1']],
      ['s/bench', ['+working0*']],
    ]);
  });

  it('is the plan itself when it is for good', () => {
    expect(swapped(bench(), true)[0]).toMatchObject({
      swapped: false,
      slot: { exercise: 'press' },
    });
  });
});

describe('percentages of a one-rep max', () => {
  const slot = { ...SLOT, percentOf: 'squat', sets: [{ x: 2, reps: '5', percent: '75' }] };
  const start = () =>
    exercise(
      'bench',
      [line('working', 0, { planned: { percent: '75' }, suggested: values({ weight: 90 }) })],
      { slot_id: 's', slot, percent_load: { loads: [] } as never },
    );

  it('count from the maximum of the exercise that takes the slot for good', () => {
    const [first] = swapped(start(), true);
    expect(first!.slot).toEqual({ id: 's', exercise: 'press', sets: slot.sets });
    expect(first!.percent_load).toBeNull();
    expect(swapped(start())[0]!.slot).toMatchObject({ percentOf: 'squat' });
  });

  it('leave the weight of the old one once it is changed', () => {
    const edited = (percent: string) => {
      const sets = [{ reps: '5', percent }];
      const change = { kind: 'edit_slot', exercise_id: 'bench', slot_id: 's', lasting: false };
      return withPending(workout([start()]), [
        { id: '1', change: { ...change, slot: { ...slot, sets } } as never },
      ]).exercises[0]!.lines[0]!.suggested;
    };
    expect(edited('75')).toMatchObject({ weight: 90 });
    expect(edited('80')).toBeNull();
  });
});

describe('other sets shown before the server has them', () => {
  const edited = (sets: object[]) => {
    const change = { kind: 'edit_slot', exercise_id: 'bench', slot_id: 's', lasting: false };
    const slot = { ...SLOT, sets };
    return withPending(workout([bench(true)]), [{ id: '1', change: { ...change, slot } as never }])
      .exercises;
  };

  it('keep what is logged', () => {
    expect(texts(edited([{ x: 3, reps: '5' }]))).toEqual([
      ['s/bench', ['working0*', 'working1', 'working2']],
    ]);
    expect(texts(edited([]))).toEqual([['s/bench', ['+working0*']]]);
  });
  it('say nothing of what to do in them until the server does', () => {
    const start = bench();
    const lines = start.lines.map((each) => ({ ...each, tip: tipOf({ weight: 80 }) }));
    const slot = { ...SLOT, sets: [{ x: 2, reps: '5' }] };
    const change = { kind: 'edit_slot', exercise_id: 'bench', slot_id: 's', lasting: false, slot };
    const [shown] = withPending(workout([{ ...start, lines }]), [
      { id: '1', change: change as never },
    ]).exercises;
    expect(shown!.lines.map((each) => each.tip)).toEqual([null, null]);
  });
});
