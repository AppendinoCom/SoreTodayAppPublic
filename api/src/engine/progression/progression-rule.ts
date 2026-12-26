import type { JsonRecord } from '../plan/program-day.js';

/**
 * How the sessions of an exercise lead to the next one (the app's `ProgressionRule`), by the words
 * the documents of routines and slots store: no rule, a step after every full session, reps before
 * weight, an open last set that may earn a double step, and more time for a timed exercise.
 */
export const PROGRESSION_RULES = ['none', 'linear', 'double', 'greyskull', 'time'] as const;
export type ProgressionRule = (typeof PROGRESSION_RULES)[number];

/**
 * The rule a document stores; null where it stores none, which on a slot means "as the routine". A
 * rule of a newer version is none: plain tips do less harm than the advice of a wrong rule.
 */
export function progressionRuleOf(stored: unknown): ProgressionRule | null {
  if (stored === undefined || stored === null) return null;
  return PROGRESSION_RULES.find((rule) => rule === stored) ?? 'none';
}

/**
 * The rule in force for a slot (the app's `ruleOf`): its own, else the routine's, as far as it fits
 * how the exercise is logged. A timed one adds time under any rule; one logged as weight and reps
 * never does; words, a list or a distance have no number a rule could raise.
 */
export function ruleOfSlot(slot: JsonRecord, routineRule: unknown): ProgressionRule {
  const picked = progressionRuleOf(slot['progression']) ?? progressionRuleOf(routineRule);
  if (picked === null || picked === 'none') return 'none';
  const mode = slot['input'] ?? 'numeric';
  if (mode === 'time') return 'time';
  return mode === 'numeric' && picked !== 'time' ? picked : 'none';
}
