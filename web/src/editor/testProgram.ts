import type { ProgramDocument, SlotDocument } from './model';
import { resolveProgramDay } from './programResolve';

export const testSlot = (id: string, change: Partial<SlotDocument> = {}): SlotDocument => ({
  id,
  exercise: `lib.${id}`,
  sets: [{ x: 3, reps: '8-10', rir: 1, rest: 120 }],
  ...change,
});

/** Two days, four weeks; week 2 has its own sets of `a`, week 4 is a deload without `c`. */
export const testProgram = (): ProgramDocument => ({
  id: 'p',
  name: 'Plan',
  days: [
    {
      id: 'd1',
      name: 'Push',
      slots: [testSlot('a'), testSlot('b'), testSlot('c', { weeks: [1, 2, 3] })],
    },
    { id: 'd2', name: 'Pull', slots: [testSlot('d')] },
  ],
  weeks: [
    {},
    { patches: { a: { sets: [{ x: 2, reps: '5', rir: 3, rest: 180 }] } } },
    {},
    { label: 'Deload', order: { d1: ['b', 'a'] } },
  ],
});

/** The exercises of a day in a week, in order. */
export const idsIn = (program: ProgramDocument, week: number, day: string): string[] =>
  (resolveProgramDay(program, week, day).slots ?? []).map((slot) => slot.id);

export const slotIn = (program: ProgramDocument, week: number, day: string, id: string) =>
  resolveProgramDay(program, week, day).slots?.find((slot) => slot.id === id);
