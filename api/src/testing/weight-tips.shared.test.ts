import { describe, expect, it } from 'vitest';

import mixed from '../../../fixtures/weight-tips-mixed.json' with { type: 'json' };
import percents from '../../../fixtures/percent-tips.json' with { type: 'json' };
import rules from '../../../fixtures/progression-rules.json' with { type: 'json' };
import tips from '../../../fixtures/weight-tips.json' with { type: 'json' };
import { sharedTipsAnswer, type TipsCase } from './shared-tips.js';

/** The cases the app reads too (`app/test/domain/tips/weight_tips_shared_test.dart`). */
describe.each([
  ['weight-tips', tips.cases],
  ['progression-rules', rules.cases],
  ['weight-tips-mixed', mixed.cases],
  ['percent-tips', percents.cases],
])('%s', (_, cases) => {
  it.each((cases as unknown as TipsCase[]).map((each) => [each.name, each] as const))(
    '%s',
    (_name, each) => {
      expect(sharedTipsAnswer(each)).toEqual(each.expected);
    },
  );
});
