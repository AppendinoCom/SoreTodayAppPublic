import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/suggested-sets.json' with { type: 'json' };
import plates from '../../../../fixtures/plate-loading.json' with { type: 'json' };
import type { WeekKind } from '../plan/week-kind.js';
import { detectBarKind } from './exercise-load.js';
import { countedSessions, previousValueOf } from './previous-values.js';
import type { DoneSet } from './sheet-types.js';

interface Case {
  name: string;
  slot: string | null;
  reset?: string;
  byText?: boolean;
  sessions: { at: string; slot?: string; week?: WeekKind; sets: Partial<DoneSet>[] }[];
  place: [string, number];
  suggested: Partial<DoneSet> | null;
}

const at = (day: string) => `${day}T10:00:00Z`;

const doneSet = (set: Partial<DoneSet> & { at?: string; edited?: string }): DoneSet => ({
  type: set.type ?? 'working',
  index: set.index ?? 0,
  weight: set.weight ?? null,
  weightText: set.weightText ?? null,
  reps: set.reps ?? null,
  seconds: set.seconds ?? null,
  meters: null,
  rir: set.rir ?? null,
  loggedAt: at(set.at ?? '2026-12-01'),
  modifiedAt: set.edited === undefined ? null : at(set.edited),
});

/** The cases the app reads too (`fixtures/suggested-sets.json`). */
describe('the set an empty row suggests', () => {
  for (const each of shared.cases as unknown as Case[]) {
    it(each.name, () => {
      const sessions = each.sessions.map((session) => ({
        at: at(session.at),
        slotId: session.slot ?? null,
        weekKind: session.week ?? 'normal',
        sets: session.sets.map(doneSet),
      }));
      const reset = each.reset === undefined ? null : at(each.reset);
      const [type, index] = each.place;
      const found = previousValueOf(
        countedSessions(sessions, each.slot, reset),
        { type, index },
        { byText: each.byText ?? false },
      );
      if (each.suggested === null) expect(found).toBeNull();
      else expect(found).toMatchObject(each.suggested);
    });
  }
});

describe('what the plates of an exercise go on', () => {
  for (const { exercise, equipment, bar } of plates.bars)
    it(exercise, () => expect(detectBarKind(exercise, equipment)).toBe(bar));
});
