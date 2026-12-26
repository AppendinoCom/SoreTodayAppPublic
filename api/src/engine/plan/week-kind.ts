import { isRecord } from './program-day.js';

/**
 * The kind of a program week, as the app decides it (`ProgramWeek.kind`). In an intro or a deload
 * week the lifter does not chase the RIR/RPE target: its sets are neither progress nor a regression.
 */
export const weekKinds = ['normal', 'intro', 'deload'] as const;
export type WeekKind = (typeof weekKinds)[number];

const isWeekKind = (value: unknown): value is WeekKind =>
  typeof value === 'string' && (weekKinds as readonly string[]).includes(value);

/**
 * A week's kind: its explicit `kind` when set, else read from its `label` — "deload" anywhere in
 * it makes a deload week, "intro" as a word an intro week, anything else a normal week.
 */
export function weekKindOf(week: unknown): WeekKind {
  if (!isRecord(week)) return 'normal';
  if (isWeekKind(week['kind'])) return week['kind'];
  const label = typeof week['label'] === 'string' ? week['label'] : '';
  if (/deload/i.test(label)) return 'deload';
  if (/\bintro\b/i.test(label)) return 'intro';
  return 'normal';
}

/** Whether a week's label says it is there to test the maxima (`isTestWeekLabel` of the app). */
export function isTestWeek(week: unknown): boolean {
  const label = isRecord(week) && typeof week['label'] === 'string' ? week['label'] : '';
  return /\btest(ing)?\b/i.test(label);
}

/** Whether a week is one to find the days for: a deload week is not, nor one to test the maxima. */
export const isUsualWeek = (week: unknown): boolean =>
  weekKindOf(week) !== 'deload' && !isTestWeek(week);

/** The kind of week `weekNumber` (from 1) of a program document; normal past its weeks. */
export function programWeekKind(program: unknown, weekNumber: number): WeekKind {
  const weeks = isRecord(program) && Array.isArray(program['weeks']) ? program['weeks'] : [];
  return weekNumber >= 1 && weekNumber <= weeks.length
    ? weekKindOf(weeks[weekNumber - 1])
    : 'normal';
}
