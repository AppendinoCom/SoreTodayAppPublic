import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { JsonRecord, SlotChangeRef } from '../../../engine/plan/program-day.js';
import { exercisesIn, formerExercisesOf } from '../../../engine/plan-update/former-exercises.js';
import { documentOf, planOf } from '../../../engine/plan-update/plan.js';
import {
  planProgramUpdate,
  type ProgramUpdate,
} from '../../../engine/plan-update/program-update.js';

/**
 * The same updates as the app (`app/test/domain/plan/update/program_update_shared_test.dart`): what
 * a newer version of a program does to the lifter's copy of it.
 */

interface Swap {
  slot: string;
  cycle: number;
  week: number;
  day: string;
  patch?: JsonRecord;
}

interface Case {
  name: string;
  stored: JsonRecord;
  original: JsonRecord | null;
  latest: JsonRecord;
  swaps?: Swap[];
  known: JsonRecord[];
  former?: JsonRecord;
  others?: { program: JsonRecord; swaps: Swap[] }[];
  cycle?: number;
  selection?: { left: string[]; removed: string[] };
  expected: unknown;
}

const { cases } = JSON.parse(
  readFileSync(new URL('../../../../../fixtures/program-updates.json', import.meta.url), 'utf8'),
) as { cases: Case[] };

const swapOf = ({ slot, cycle, week, day, patch }: Swap): SlotChangeRef => ({
  ...{ slotId: slot, cycle, weekNumber: week, dayId: day },
  ...{ patch: patch ?? null, changedAt: null },
});

const updateOf = (json: Case): ProgramUpdate<SlotChangeRef> =>
  planProgramUpdate({
    stored: planOf(json.stored),
    original: json.original && planOf(json.original),
    latest: planOf(json.latest),
    swaps: (json.swaps ?? []).map(swapOf),
    known: new Map(exercisesIn({ exercises: json.known }).map((each) => [each.id, each])),
    former: formerExercisesOf([json.former ?? {}]),
    others: (json.others ?? []).map(({ program, swaps }) => ({
      plan: planOf(program),
      swaps: swaps.map(swapOf),
    })),
    cycle: json.cycle ?? 1,
    ...(json.selection && {
      selection: {
        left: new Set(json.selection.left),
        removed: new Set(json.selection.removed),
      },
    }),
  });

/** The update as both write it into the cases. */
const told = (update: ProgramUpdate<SlotChangeRef>) => ({
  kind: update.kind,
  canChoose: update.canChoose,
  program: documentOf(update.plan),
  original: documentOf(update.original),
  swaps: update.swaps.map((swap) => ({
    ...{ slot: swap.slotId, cycle: swap.cycle, week: swap.weekNumber, day: swap.dayId },
    ...(swap.patch && { patch: swap.patch }),
  })),
  changes: update.changes.map(({ dayName: day, slotId: slot, ...change }) => ({
    ...change,
    ...{ day, slot },
  })),
  own: update.own.map(({ dayName: day, slotId: slot, name, weeks }) => ({
    slot,
    name,
    day,
    weeks,
  })),
  exercises: update.exercises.map(({ to: { id, name, video, note, subs, equipment } }) => ({
    ...{ id, name, video, note, subs, equipment },
  })),
  renames: update.renames,
  formerSlots: Object.fromEntries(update.formerSlots),
});

describe('an update of a program, as in the app', () => {
  it.each(cases.map((json) => [json.name, json] as const))('%s', (_name, json) => {
    expect(told(updateOf(json))).toEqual(json.expected);
  });
});
