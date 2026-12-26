import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/workout-sheet.json' with { type: 'json' };
import type { JsonRecord } from '../plan/program-day.js';
import { removeSetAt } from './set-removal.js';
import { sheetKey, sheetProgress, type DoneExercise, type SheetLine } from './sheet-types.js';
import { buildWorkoutSheets } from './sheet.js';

interface Row {
  exercise: string;
  slot?: string;
  sets: string[];
  skipped?: boolean;
  completed?: boolean;
  extra?: Record<string, number>;
  removed?: Record<string, number[]>;
}

/** `working1` as a logged set. */
const doneSet = (text: string) => ({
  type: text.replace(/\d+$/, ''),
  index: Number(/\d+$/.exec(text)?.[0]),
  ...{ weight: null, weightText: null, reps: 8, seconds: null, meters: null, rir: null },
  loggedAt: '2026-12-22T09:00:00Z',
  modifiedAt: null,
});

const doneExercise = (row: Row): DoneExercise => ({
  exerciseId: row.exercise,
  slotId: row.slot ?? null,
  skipped: row.skipped ?? false,
  completedAt: row.completed === true ? '2026-12-22T09:30:00Z' : null,
  extraSets: row.extra ?? null,
  removedSets: row.removed ?? null,
  sets: row.sets.map(doneSet),
});

const text = (line: SheetLine) =>
  `${line.extra ? '+' : ''}${line.type}${line.index}${line.logged === null ? '' : '*'}`;

/** The cases the app reads too (`fixtures/workout-sheet.json`). */
describe('a workout lined up against its plan', () => {
  for (const each of shared.cases) {
    it(each.name, () => {
      const rows = (each.rows as Row[]).map(doneExercise);
      const order = 'order' in each ? (each.order ?? null) : null;
      const plan = 'plan' in each ? each.plan : shared.plan;
      const sheets = buildWorkoutSheets(plan as JsonRecord[], rows, order);
      expect(sheets.map((sheet) => [sheetKey(sheet), sheet.lines.map(text).join(' ')])).toEqual(
        each.sheets,
      );
      expect(sheetProgress(sheets)).toEqual({ done: each.done, total: each.total });
    });
  }
});

describe('taking a set out', () => {
  for (const { name, dropped, left, ...sets } of shared.removals)
    it(name, () => expect(removeSetAt(sets)).toEqual({ dropped, removed: left }));
});
