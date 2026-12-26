import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { entryWorkout, type CardioEntry } from '../../engine/cardio/entry.js';
import {
  mergeMetrics,
  spreadOverSession,
  type CardioMetrics,
} from '../../engine/cardio/metrics.js';

interface SharedCases {
  entries: { entry: CardioEntry; workout: Record<string, unknown> }[];
  spread: { metrics: CardioMetrics; sets: number; result: CardioMetrics[] }[];
  merge: { old: CardioMetrics | null; given: CardioMetrics; result: CardioMetrics | null }[];
}

// The app is the reference: app/test/domain/cardio/cardio_entries_shared_test.dart reads the same file.
const cases = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-entries.json', import.meta.url), 'utf8'),
) as SharedCases;

describe('cardio logged after the fact (shared cases with the app)', () => {
  it.each(cases.entries)('stores $entry as a workout', ({ entry, workout }) => {
    const made = entryWorkout(entry, 'w', 'Session');
    expect({
      completed_at: made.completedAt,
      exercise: made.exerciseId,
      slot: made.slotId,
      plan: made.plan,
      set: made.set,
    }).toEqual(workout);
  });

  it.each(cases.spread)('spreads details over $sets sets', ({ metrics, sets, result }) => {
    expect(spreadOverSession(metrics, sets)).toEqual(result);
  });

  it.each(cases.merge)('joins $given to $old', ({ old, given, result }) => {
    expect(mergeMetrics(old, given)).toEqual(result);
  });
});
