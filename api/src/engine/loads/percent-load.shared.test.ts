import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/percent-load.json' with { type: 'json' };
import plateCases from '../../../../fixtures/plate-loading.json' with { type: 'json' };
import type { DoneSet } from '../workout/sheet-types.js';
import { tipSettingsOf } from '../tips/tip-settings.js';
import { percentLoadOf, plannedGrid, recentMax } from './percent-load.js';
import { isPercentLabel, percentLabel, percentOf } from './percent-target.js';
import { PlateLoading } from './plate-loading.js';

const NOW = new Date('2026-12-22T18:00:00Z');
const daysAgo = (days: number) => new Date(NOW.getTime() - days * 86_400_000).toISOString();

interface Case {
  name: string;
  exercise: { name: string; equipment: string[] };
  settings?: Record<string, unknown>;
  gym?: { equipment: string[]; weights?: unknown };
  sessions: { daysAgo: number; sets: Partial<DoneSet>[] }[];
  resetDaysAgo?: number;
  percent: string;
  load: [number, number] | null;
}

const doneSet = (set: Partial<DoneSet>, index: number, at: string): DoneSet => ({
  ...{ type: 'working', index, weight: null, weightText: null, reps: null, seconds: null },
  ...{ meters: null, rir: null, loggedAt: at, modifiedAt: null },
  ...set,
});

function loadOf(each: Case) {
  const settings = tipSettingsOf(new Map(Object.entries(each.settings ?? {})));
  const gym = each.gym && {
    equipment: each.gym.equipment,
    weights: each.gym.weights,
  };
  const sessions = each.sessions.map(({ daysAgo: days, sets }) => ({
    ...{ at: daysAgo(days), slotId: null, weekKind: 'normal' as const },
    sets: sets.map((set, index) => doneSet(set, index, daysAgo(days))),
  }));
  const reset = each.resetDaysAgo === undefined ? null : daysAgo(each.resetDaysAgo);
  const max = recentMax(sessions, reset, NOW);
  if (max === null) return null;
  const grid = plannedGrid(each.exercise, gym ?? null, settings);
  return percentLoadOf(each.percent, max, each.exercise, grid);
}

/** The cases the app reads too (`fixtures/percent-load.json`). */
describe('what a percentage of the maximum comes to', () => {
  for (const each of shared.cases as unknown as Case[]) {
    it(each.name, () => {
      const load = loadOf(each);
      if (each.load === null) return expect(load).toBeNull();
      expect(load?.from).toBeCloseTo(each.load[0], 3);
      expect(load?.to).toBeCloseTo(each.load[1], 3);
    });
  }
});

describe('how a percentage reads', () => {
  for (const { value, label } of shared.texts)
    it(`${JSON.stringify(value)} is ${label ?? 'none'}`, () => {
      const target = percentOf(value);
      expect(target === null ? null : percentLabel(target)).toBe(label);
      if (target !== null) expect(isPercentLabel(percentLabel(target))).toBe(true);
    });

  it('is written one way only', () => {
    for (const written of ['75 %', '72,5', '80-75', '0', 75, null, '75–80'])
      expect(isPercentLabel(written)).toBe(false);
  });
});

describe('what plates make', () => {
  for (const { name, bar, plates, sides, weight, atOrBelow, atOrAbove } of plateCases.loads)
    it(name, () => {
      const loading = new PlateLoading({ bar, plates, sides });
      expect(loading.atOrBelow(weight)).toBe(atOrBelow);
      expect(loading.atOrAbove(weight)).toBe(atOrAbove);
    });
});
