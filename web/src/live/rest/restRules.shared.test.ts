import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/rest-after-set.json';
import type { LiveExercise, LiveSet } from '../../api/types';
import type { PlannedSet, SlotDocument } from '../../editor/model';
import { exercise, line, loggedAs } from '../testWorkout';
import { lineAt } from '../types';
import { restAfterSet } from './restRules';

/** The cases the app reads too (`fixtures/rest-after-set.json`). */

interface Row {
  exercise: string;
  slot?: string;
  sets: string[];
  skipped?: boolean;
  extra?: Record<string, number>;
}
interface Case {
  name: string;
  after: [string, string, number];
  rows: Row[];
  first?: boolean;
  timer?: boolean;
  rest: { seconds: number; kind: string } | null;
  open: string | null;
}

const linesOf = (type: (set: PlannedSet) => string, sets: readonly PlannedSet[] = []): LiveSet[] =>
  sets
    .flatMap((set) => Array.from({ length: Number(set.x ?? 1) }, () => set))
    .map((set, index) => line(type(set), index, { planned: set as LiveSet['planned'] }));

function withRow(sheet: LiveExercise, row: Row | undefined): LiveExercise {
  return {
    ...sheet,
    skipped: row?.skipped ?? false,
    lines: sheet.lines.map((each) => ({
      ...each,
      logged: row?.sets.includes(`${each.type}${each.set_index}`)
        ? loggedAs(each.type, each.set_index)
        : null,
    })),
  };
}

function sheetsOf(plan: readonly SlotDocument[], rows: readonly Row[]): LiveExercise[] {
  const planned = plan.map((slot) =>
    withRow(
      exercise(
        slot.exercise!,
        [
          ...linesOf(() => 'warmup', slot.warmups),
          ...linesOf(() => 'working', slot.sets),
          ...linesOf((set) => String(set.type), slot.extensions),
        ],
        {
          ...{ slot_id: slot.id, input_mode: slot.input ?? 'numeric' },
          slot: slot as LiveExercise['slot'],
        },
      ),
      rows.find((row) => row.slot === slot.id),
    ),
  );
  const outside = rows
    .filter((row) => row.slot === undefined)
    .map((row) => {
      const lines = linesOf(() => 'working', [{ x: row.extra?.working ?? 1 }]);
      return withRow(exercise(row.exercise, lines, { slot_id: null }), row);
    });
  return [...planned, ...outside];
}

describe('what follows a logged set', () => {
  it.each(shared.cases as unknown as Case[])('$name', (given) => {
    const exercises = sheetsOf(shared.plan as unknown as SlotDocument[], given.rows);
    const [key, type, set_index] = given.after;
    const sheet = exercises.find((each) => each.key === key)!;
    const decision = restAfterSet({
      ...{ exercises, exercise: sheet, line: lineAt(sheet, { type, set_index })! },
      ...{ isFirstLog: given.first !== false, timerEnabled: given.timer !== false },
    });
    expect(decision).toEqual({ rest: given.rest, open: given.open });
  });
});
