import { describe, expect, it } from 'vitest';

import shared from '../../../fixtures/rule-steps.json' with { type: 'json' };
import type { WeightUnit } from '../engine/loads/lifter-unit.js';
import { WeightGrid } from '../engine/loads/weight-grid.js';
import { listedWeights } from '../engine/loads/weight-steps.js';
import { nextRuleStep } from '../engine/progression/next-step.js';
import { ruleOfSlot, type ProgressionRule } from '../engine/progression/progression-rule.js';
import { exerciseHistoryOf } from '../engine/tips/exercise-history.js';
import { daysAgo, sessionsOf, writtenStep, type TipsCase } from './shared-tips.js';

/** The cases the app reads too (`app/test/domain/progression/rule_steps_shared_test.dart`). */

interface ChoiceCase {
  name: string;
  own?: string;
  routine?: string;
  input?: string;
  expected: ProgressionRule;
}

interface StepCase extends Pick<TipsCase, 'sessions' | 'reset'> {
  name: string;
  rule: ProgressionRule;
  plan: (string | null)[];
  unit?: WeightUnit;
  weights?: number[];
  expected: Record<string, unknown> | null;
}

const nextStepOf = ({ rule, plan, unit = 'kg', weights, sessions, reset }: StepCase) =>
  nextRuleStep({
    rule,
    working: plan.map((reps) => ({ type: 'working', reps })),
    history: exerciseHistoryOf(sessionsOf({ sessions }, 'x'), null, daysAgo(reset)),
    grid: new WeightGrid({
      unit,
      steps: weights === undefined ? null : listedWeights(weights, true),
    }),
  });

describe('the rule in force', () => {
  it.each(shared.choices as unknown as ChoiceCase[])(
    '$name',
    ({ own, routine, input, expected }) => {
      expect(ruleOfSlot({ progression: own, input }, routine)).toBe(expected);
    },
  );
});

describe('the next step', () => {
  it.each(shared.steps as unknown as StepCase[])('$name', (each) => {
    const step = nextStepOf(each);
    expect(step === null ? null : writtenStep(step)).toEqual(each.expected);
    expect(step?.repsMax).toBe(step?.repsMin);
  });
});
