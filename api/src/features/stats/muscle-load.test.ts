import { describe, expect, it } from 'vitest';
import {
  aimOf,
  gradedSets,
  muscleLoads,
  outlookOf,
  weeklyRange,
} from '../../engine/stats/muscle-load.js';
import { muscleWork } from '../../engine/stats/muscle-period.js';
import { periodOf, wholeWeeksOf } from '../../engine/stats/period.js';
import { calendar, sets, workout } from '../../testing/training-log.js';
import type { InfoOf } from '../../engine/stats/log.js';

const aim = aimOf({ goal: null, level: null });

const muscles: Record<string, [string[], string[]]> = {
  row: [['Lats', 'Mid Back'], ['Biceps']],
  pulldown: [['Lats'], ['Mid Back']],
  shrug: [['Traps'], []],
};
const infoOf: InfoOf = (id) => {
  const known = muscles[id];
  return (
    known && {
      name: id,
      primaryMuscles: known[0],
      secondaryMuscles: known[1],
      libraryId: null,
      inputMode: null,
    }
  );
};
const work = muscleWork(
  [
    workout('2026-03-02', { row: sets(4), pulldown: sets(3), shrug: sets(5) }),
    workout('2026-03-09', { row: sets(6) }),
  ],
  infoOf,
  calendar,
);

describe('the load of a muscle', () => {
  it('counts a set of the back once, by its larger part', () => {
    expect(gradedSets(work).get('Back')).toBe(13);
    const loadOf = muscleLoads(work, 2, aim);
    expect(loadOf('Lats')).toEqual({ state: 'below', setsPerWeek: 6.5, weeks: 2 });
    expect(loadOf('Mid Back')).toEqual(loadOf('Lats'));
  });

  it('is not judged for a muscle without a range, nor without a whole week', () => {
    expect(weeklyRange('Traps', aim)).toBeNull();
    expect(muscleLoads(work, 2, aim)('Traps')).toBeNull();
    expect(muscleLoads([], 0, aim)('Chest')).toBeNull();
  });

  it('is judged on whole weeks: the running one is left out', () => {
    const period = periodOf(4, '2026-03-18', '2026-01-05', calendar);
    expect(wholeWeeksOf(period, calendar)).toEqual({
      from: '2026-02-23',
      to: '2026-03-15',
      weeks: 3,
    });
    expect(wholeWeeksOf(periodOf(1, '2026-03-18', '2026-01-05', calendar), calendar)).toBeNull();
  });
});

describe('aimOf', () => {
  it("takes the profile's goal and level, else the app's defaults", () => {
    expect(aimOf({ goal: 'loseFat', level: 'advanced' })).toEqual({
      goal: 'loseFat',
      level: 'advanced',
    });
    expect(aimOf({ goal: 'fly', level: null })).toEqual({
      goal: 'buildMuscle',
      level: 'intermediate',
    });
  });
});

describe('the outlook of a muscle', () => {
  it('while building needs both the sets and rising lifts', () => {
    expect(outlookOf('buildMuscle', 48, 'within', 'progressing')).toBe('met');
    expect(outlookOf('buildMuscle', 24, 'below', 'progressing')).toBe('under');
    expect(outlookOf('buildMuscle', 48, 'within', 'stagnating')).toBe('standing');
    expect(outlookOf('buildMuscle', 48, 'within', 'notEnoughData')).toBe('unknown');
    expect(outlookOf('buildMuscle', 48, 'within', null)).toBe('unknown');
  });

  it('says falling lifts first and then too many sets', () => {
    expect(outlookOf('buildMuscle', 96, 'above', 'declining')).toBe('falling');
    expect(outlookOf('buildMuscle', 96, 'above', 'progressing')).toBe('over');
    expect(outlookOf('getStronger', 130, 'farAbove', 'progressing')).toBe('over');
  });

  it('of another goal is met by the lifts alone', () => {
    expect(outlookOf('getStronger', 12, 'below', 'progressing')).toBe('met');
    expect(outlookOf('getStronger', 12, 'below', 'stagnating')).toBe('under');
    expect(outlookOf('getStronger', 40, 'within', 'stagnating')).toBe('standing');
  });

  it('while losing fat is met by lifts that hold', () => {
    expect(outlookOf('loseFat', 12, 'below', 'holding')).toBe('met');
    expect(outlookOf('loseFat', 12, 'below', 'stagnating')).toBe('met');
    expect(outlookOf('generalFitness', 40, 'within', 'holding')).toBe('standing');
  });

  it('goes by the lifts alone where there is no range', () => {
    expect(outlookOf('buildMuscle', 10, null, 'progressing')).toBe('met');
    expect(outlookOf('buildMuscle', 10, null, null)).toBe('unknown');
    expect(outlookOf('buildMuscle', 0, null, null)).toBe('untrained');
  });
});
