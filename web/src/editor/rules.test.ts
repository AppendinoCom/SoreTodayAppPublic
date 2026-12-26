import { describe, expect, it } from 'vitest';
import type { SlotDocument } from './model';
import { inheritedRule, slotRules, wholeRules, withRule } from './rules';

const slot = (change: Partial<SlotDocument> = {}): SlotDocument => ({ id: 's', ...change });
const values = (choices: { value: string }[]) => choices.map(({ value }) => value);

describe('the rules to pick from', () => {
  it('are the weight rules for a lift, with the one of the day first', () => {
    const rules = slotRules(slot(), { what: 'day', rule: 'double' });
    expect(values(rules)).toEqual(['', 'none', 'linear', 'double', 'greyskull']);
    expect(rules[0]?.label).toBe('Like the day: Double progression');
  });

  it('do not name a rule of the whole that is not known', () => {
    expect(slotRules(slot(), { what: 'routine', rule: null })[0]?.label).toBe('Like the routine');
  });

  it('are adding time or nothing for a timed exercise', () => {
    const rules = slotRules(slot({ input: 'time' }), { what: 'routine', rule: 'linear' });
    expect(values(rules)).toEqual(['', 'none', 'time']);
    expect(rules[0]?.label).toBe('Like the routine: Add time');
  });

  it('are none for words, a list or cardio', () => {
    for (const input of ['text', 'choice', 'distance'])
      expect(slotRules(slot({ input }), { what: 'day', rule: 'linear' })).toEqual([]);
  });

  it('never offer adding time for a whole day, but keep the one it came with', () => {
    expect(values(wholeRules(undefined))).toEqual(['none', 'linear', 'double', 'greyskull']);
    expect(values(wholeRules('time'))).toContain('time');
    expect(
      values(slotRules(slot({ progression: 'wave' }), { what: 'day', rule: undefined })),
    ).toContain('wave');
  });
});

describe('the rule that is followed', () => {
  it('fits how the exercise is logged', () => {
    expect(inheritedRule('numeric', 'greyskull')).toBe('greyskull');
    expect(inheritedRule('numeric', 'time')).toBe('none');
    expect(inheritedRule('time', 'greyskull')).toBe('time');
    expect(inheritedRule('time', undefined)).toBe('none');
    expect(inheritedRule('choice', 'linear')).toBe('none');
  });

  it('is kept as none, so the exercise does not follow its day', () => {
    expect(withRule(slot(), 'none')).toEqual({ id: 's', progression: 'none' });
    expect(withRule(slot({ progression: 'none' }), '')).toEqual({ id: 's' });
    expect(withRule(slot(), 'linear').progression).toBe('linear');
  });
});
