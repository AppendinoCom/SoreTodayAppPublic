import { describe, expect, it } from 'vitest';
import type { LiveExercise } from '../../api/types';
import { tipOf } from '../testWorkout';
import {
  breakText,
  easyWeekText,
  readinessText,
  stepReason,
  tipReason,
  tipTarget,
  type SetTip,
} from './tipText';

/** The words are those of the app (`app/lib/l10n/app_en.arb`, `tip…`, `ruleTip…`, `rdWorkout…`). */

const KG = { weight: 'kg', effort: 'rir' } as const;
const target = (some: Partial<SetTip>, units: Parameters<typeof tipTarget>[1] = KG, easy = false) =>
  tipTarget(tipOf(some), units, easy);
const reason = (some: Partial<SetTip>) => tipReason(tipOf(some), null, 'kg');

type Step = NonNullable<LiveExercise['progression']>;
const step = (some: Partial<Step>): Step => ({
  ...{ rule: 'linear', outcome: 'up', weight: null, base_weight: null, reps: null },
  ...{ seconds: null, base_seconds: null, reached: null, misses: 0, miss_limit: null },
  ...some,
});

const eased = {
  ...{ level: 'lighter' as const, score: 28, cardio_only: false, cardio_change: null },
};

describe('what a set aims for', () => {
  it('is a weight with a range, one number or as many reps as possible', () => {
    expect(target({ weight: 82.5, reps_min: 6, reps_max: 8 })).toBe('82.5 kg × 6-8');
    expect(target({ weight: 60, reps_min: 5, reps_max: 5 })).toBe('60 kg × 5');
    expect(target({ weight: 60, reps_min: 5, reps_max: 5, or_more: true })).toBe('60 kg × 5+');
    expect(target({ weight: 61.235 })).toBe('61.24 kg');
  });

  it('is in the units of the lifter', () => {
    const pounds = { weight: 'lb', effort: 'rpe' } as const;
    expect(target({ weight: 61.235, reps_min: 6, reps_max: 8, rir: 1 }, pounds)).toBe(
      '135 lb × 6-8 · RPE 9',
    );
  });

  it('is reps or a time alone where nothing is loaded', () => {
    expect(target({ reps_min: 12, reps_max: 12 })).toBe('12 reps');
    expect(target({ reps_min: 1, reps_max: 1 })).toBe('1 rep');
    expect(target({ seconds: 35 })).toBe('35 s');
  });

  it('names the effort as a limit in an easy week, and not at all when it is hidden', () => {
    expect(target({ weight: 60, rir: 3 })).toBe('60 kg · RIR 3');
    expect(target({ weight: 60, rir: 3 }, KG, true)).toBe('60 kg · RIR 3+');
    expect(target({ weight: 60, rir: 3 }, { weight: 'kg', effort: 'rpe' }, true)).toBe(
      '60 kg · RPE ≤7',
    );
    expect(target({ weight: 60, rir: 3 }, { weight: 'kg', effort: null })).toBe('60 kg');
  });
});

describe('why', () => {
  it.each<[Partial<SetTip>, string]>([
    [{ reason: 'warmup', factor: 0.6 }, '60% of working weight'],
    [{ reason: 'warmupHistory', weight: 40, base_weight: 40 }, 'your warm-up last time'],
    [{ reason: 'warmupHistory', weight: 45, base_weight: 40 }, 'your warm-up, scaled to today'],
    [{ reason: 'historyIncrease' }, 'top reps last time'],
    [{ reason: 'aimHigher', base_reps: 7 }, 'more than 7 reps'],
    [{ reason: 'aimHigher', base_reps: 1 }, 'more than 1 rep'],
    [{ reason: 'deload', factor: 0.85 }, 'deload, 85% of usual'],
    [{ reason: 'derived', factor: 0.75 }, '75% of working set'],
    [{ reason: 'derived', factor: 1 }, 'same as working set'],
    [
      { reason: 'harderChoice', base_reps: 15, base_weight_text: 'Yellow', weight_text: 'Red' },
      '15 reps at Yellow last time: try Red',
    ],
  ])('%o', (tip, words) => expect(reason(tip)).toBe(words));

  it('has words for every reason there is', () => {
    const plain: SetTip['reason'][] = [
      ...(['warmupAdjusted', 'historyDecrease', 'syncedToHeaviest', 'sessionIncrease'] as const),
      ...(['sessionTopHit', 'sessionCarry', 'sessionDecrease', 'warmupIncrease'] as const),
      ...(['warmupDecrease', 'warmupBased', 'afterBreak', 'intro', 'readinessHold'] as const),
      'readinessLighter',
    ];
    for (const each of plain) expect(reason({ reason: each }), each).not.toBe('');
  });
});

describe('the next step of a rule', () => {
  it.each<[Partial<Step>, string]>([
    [{ outcome: 'up', weight: 102.5, base_weight: 100, reached: 5 }, '+2.5 kg: all sets hit 5'],
    [{ outcome: 'doubleUp', weight: 65, base_weight: 60, reached: 11 }, '+5 kg: last set 11 reps'],
    [{ outcome: 'climb' }, 'same weight, one more rep'],
    [{ outcome: 'hold', misses: 1, miss_limit: 3 }, 'missed reps, again (1 of 3)'],
    [{ outcome: 'reset', misses: 1 }, 'reset −10 %: missed reps'],
    [{ outcome: 'reset', misses: 3 }, 'reset −10 %: 3 misses in a row'],
    [{ outcome: 'repsUp', reached: 10 }, '+1 rep: all sets hit 10'],
    [{ outcome: 'repsHold', reps: 11 }, 'again, every set to 11'],
    [{ outcome: 'timeUp', seconds: 35, base_seconds: 30 }, '+5 s: held every set'],
    [{ outcome: 'timeHold' }, 'a set came up short, again'],
    [{ outcome: 'timeReset', misses: 3 }, 'reset −10 %: 3 short in a row'],
  ])('%o', (says, words) => expect(stepReason(step(says), 'kg')).toBe(words));

  it('stands where the set says it goes by the rule, in the units of the lifter', () => {
    const up = step({ weight: 102.058, base_weight: 99.79, reached: 5 });
    expect(tipReason(tipOf({ reason: 'rule' }), up, 'lb')).toBe('+5 lb: all sets hit 5');
    expect(tipReason(tipOf({ reason: 'rule' }), null, 'lb')).toBe('');
  });
});

describe('what goes for a whole exercise or workout', () => {
  it('names an easy week and its effort as a limit where the plan sets a fitting one', () => {
    expect(easyWeekText('deload', 3, 'rir')).toBe('Deload · RIR 3 or more. Go lighter today.');
    expect(easyWeekText('deload', 3, 'rpe')).toBe('Deload · RPE 7 at most. Go lighter today.');
    expect(easyWeekText('deload', 1, 'rir')).toBe('Deload · go lighter today.');
    expect(easyWeekText('deload', 3, null)).toBe('Deload · go lighter today.');
    expect(easyWeekText('intro', 2, 'rir')).toBe(
      'Intro week · RIR 2 or more. Stay well short of failure.',
    );
    expect(easyWeekText('intro', null, 'rir')).toBe('Intro week · stay well short of failure.');
  });

  it('counts the days of a break', () => {
    expect(breakText(14)).toBe("14 days since your last workout. Don't add weight yet.");
  });

  it('says what easing changed in the cardio', () => {
    const main = { seconds_before: 2100, seconds_after: 1560, zone: 2 };
    const cardio = { ...eased, cardio_only: true };
    const intervals = { rounds: 4, seconds: 60 };
    expect(readinessText({ ...cardio, cardio_change: { ...main, intervals } })).toBe(
      'Readiness 28 · easier cardio today: 4 × 1:00 intervals replaced by 26:00 steady in zone 2.',
    );
    expect(readinessText({ ...cardio, cardio_change: { ...main, intervals: null } })).toBe(
      'Readiness 28 · easier cardio today: zone 2, 26:00 instead of 35:00.',
    );
    // With lifts made lighter too, the line is about them.
    expect(readinessText({ ...eased, cardio_change: { ...main, intervals } })).toBe(
      'Readiness 28 · lighter today: one set fewer, no added weight.',
    );
  });

  it('says how the workout was eased for Readiness', () => {
    expect(readinessText({ ...eased, level: 'hold', score: 41 })).toBe(
      'Readiness 41 · same weights as last time today.',
    );
    expect(readinessText({ ...eased, score: null })).toBe(
      'Lighter today: one set fewer, no added weight.',
    );
    expect(readinessText({ ...eased, cardio_only: true })).toBe(
      'Readiness 28 · easier cardio today: zone 2, about a quarter shorter.',
    );
  });
});
