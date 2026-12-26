import { describe, expect, it } from 'vitest';

import shared from '../../../fixtures/choice-progress.json' with { type: 'json' };
import { estimatedBandLoad } from '../engine/bands/band-load.js';
import type { BandedExercise } from '../engine/bands/band-role.js';
import { assistedVariantOf, needsAssistance, startingBand } from '../engine/bands/band-start.js';
import { choiceProgressOf, choiceRecordsOf, choiceTipOf } from '../engine/bands/choice-progress.js';
import type { ChoiceSet } from '../engine/bands/choice-progress.js';
import { easiestFirst, scaleFrom } from '../engine/bands/choice-scale.js';
import { slotScale } from '../engine/bands/gym-bands.js';
import { plannedSetsOf } from '../engine/plan/planned-sets.js';
import type { DoneSet } from '../engine/workout/sheet-types.js';

/** The cases the app reads too (`app/test/domain/choices/choice_progress_shared_test.dart`). */

interface Session {
  day: number;
  other?: boolean;
  sets: string[];
}

interface Case {
  name: string;
  exercise: BandedExercise;
  other?: BandedExercise;
  slot: Record<string, unknown>;
  weights?: unknown;
  bodyweight?: number;
  sessions: Session[];
  expected: Record<string, unknown>;
}

const SET = /^(warmup )?(.+?) x(\d+|-)(?:@([\d.]+))?$/;

/** `Green x8@2` or `- x3`, a warm-up with `warmup ` before it. */
function done(text: string, index: number, at: string): DoneSet {
  const [, warmup, label, reps, rir] = SET.exec(text) ?? [];
  return {
    ...{ type: warmup === undefined ? 'working' : 'warmup', index, loggedAt: at },
    weightText: label === undefined || label === '-' ? null : label,
    reps: reps === '-' ? null : Number(reps),
    rir: rir === undefined ? null : Number(rir),
    ...{ weight: null, seconds: null, meters: null, modifiedAt: null },
  };
}

const START = Date.parse('2026-12-01T09:00:00Z');

function sessionsOf({ sessions }: Case) {
  return sessions.map(({ day, other, sets }) => {
    const at = new Date(START + day * 24 * 60 * 60 * 1000).toISOString();
    const exerciseId = other === true ? 'y' : 'x';
    return { day, at, exerciseId, sets: sets.map((text, index) => done(text, index, at)) };
  });
}

const written = <T extends { day: number }>({ session, ...set }: ChoiceSet<T>) => ({
  ...set,
  day: session.day,
});

function answer(each: Case): Record<string, unknown> {
  const { exercise, other, weights = null, bodyweight = null } = each;
  const slot = { id: 's', exercise: 'x', ...each.slot };
  const scale = slotScale(slot, exercise, weights) ?? scaleFrom(null);
  const sessions = sessionsOf(each);
  const own = sessions.filter((session) => session.exerciseId === 'x');
  const planned = plannedSetsOf(slot)[0] ?? null;
  const { hardest, mostReps } = choiceRecordsOf(own, scale);
  const estimate = (label: string) => {
    const kilograms = estimatedBandLoad({ role: scale.band, label, weights, bodyweight });
    return kilograms === null ? null : Math.round(kilograms * 10000) / 10000;
  };
  return {
    easiestFirst: easiestFirst(scale).map(({ label }) => label),
    progress: choiceProgressOf(own, scale).map(written),
    hardest: hardest && written(hardest),
    mostReps: mostReps.map(written),
    tip: choiceTipOf(scale, planned, own.at(-1)?.sets[0] ?? null),
    start: startingBand(scale, 'x', sessions, planned),
    estimates: Object.fromEntries(scale.values.map(({ label }) => [label, estimate(label)])),
    ...(other !== undefined && {
      variant:
        assistedVariantOf({ ...exercise, id: 'x' }, [
          { ...exercise, id: 'x' },
          { ...other, id: 'y' },
        ])?.id ?? null,
      needsAssistance: needsAssistance('x', 'y', sessions),
    }),
  };
}

describe('progress on a list', () => {
  const cases = shared.cases as unknown as Case[];
  it.each(cases.map((each) => [each.name, each] as const))('%s', (_name, each) => {
    expect(answer(each)).toEqual(each.expected);
  });
});
