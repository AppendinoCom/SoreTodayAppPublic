import type { SlotDocument } from './model';
import { t } from '../text/text';

/** The progression rules in the app's words, and which of them an exercise can follow. */

export interface RuleChoice {
  value: string;
  label: string;
  /** What it does, in one line. */
  help: string;
}

const RULES: readonly RuleChoice[] = [
  {
    value: 'none',
    label: t('Classic tips'),
    help: t('Tips on every set: next weight and reps from your best sets, as in SoreToday.'),
  },
  {
    value: 'linear',
    label: t('Linear'),
    help: t('All sets hit the target: one step heavier next time.'),
  },
  {
    value: 'double',
    label: t('Double progression'),
    help: t('Climb the rep range, then add weight and start at the bottom.'),
  },
  {
    value: 'greyskull',
    label: t('Greyskull LP'),
    help: t('Last set to the max; 10+ reps is a double step, a miss −10 %.'),
  },
  {
    value: 'time',
    label: t('Add time'),
    help: t('Every set held the whole time: 5 s longer next time.'),
  },
];

const RULES_OF_WEIGHT = ['none', 'linear', 'double', 'greyskull'];

const named = (rule: string): RuleChoice =>
  RULES.find(({ value }) => value === rule) ?? { value: rule, label: rule, help: '' };

export const ruleName = (rule: string): string => named(rule).label;

const choicesOf = (rules: readonly string[], picked: string | undefined): RuleChoice[] =>
  // One a plan came with stays there to be seen, even where the app would not offer it.
  [...new Set(picked === undefined ? rules : [...rules, picked])].map(named);

/** The rules a whole routine or day may follow; adding time is for one exercise. */
export const wholeRules = (picked: string | undefined): RuleChoice[] =>
  choicesOf(RULES_OF_WEIGHT, picked);

/**
 * The rules an exercise logged as `mode` can follow: the weight rules for weight × reps, adding
 * time for a timed one, nothing to pick for words, a list or time and distance (`rulesForMode`).
 */
export function rulesForMode(mode: string): readonly string[] {
  if (mode === 'numeric') return RULES_OF_WEIGHT;
  return mode === 'time' ? ['none', 'time'] : ['none'];
}

/** The rule of the whole made to fit how the exercise is logged (`inheritedRuleOf` of the app). */
export function inheritedRule(mode: string, whole: string | undefined): string {
  if (whole === undefined || whole === 'none') return 'none';
  if (mode === 'time') return 'time';
  return mode === 'numeric' && whole !== 'time' ? whole : 'none';
}

/** The routine or the day an exercise stands in, and the rule set for all of it. */
export interface Whole {
  what: 'routine' | 'day';
  /** Null where it is not known, in the middle of a workout. */
  rule: string | null | undefined;
}

function likeWhole(what: Whole['what'], rule: string | null): string {
  if (rule === null) return what === 'routine' ? t('Like the routine') : t('Like the day');
  return what === 'routine'
    ? t('Like the routine: {rule}', { rule })
    : t('Like the day: {rule}', { rule });
}

/** What an exercise may follow, its whole's rule first; none where there is nothing to choose. */
export function slotRules(slot: SlotDocument, whole: Whole): RuleChoice[] {
  const mode = slot.input ?? 'numeric';
  const rules = rulesForMode(mode);
  if (rules.length < 2) return [];
  const followed = whole.rule === null ? null : ruleName(inheritedRule(mode, whole.rule));
  return [
    {
      value: '',
      label: likeWhole(whole.what, followed),
      help: t('Follows the rule set for all exercises.'),
    },
    ...choicesOf(rules, slot.progression),
  ];
}

/** The exercise with its own rule, `none` included; empty to follow its whole. */
export function withRule(slot: SlotDocument, rule: string): SlotDocument {
  const next: SlotDocument = { ...slot };
  if (rule === '') delete next.progression;
  else next.progression = rule;
  return next;
}
