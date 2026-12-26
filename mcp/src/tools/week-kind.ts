/**
 * The kind of a program week, as the app and the API decide it (`ProgramWeek.kind`,
 * api/src/engine/plan/week-kind.ts): the explicit `kind` when set, else read from the label.
 */
export type WeekKind = 'normal' | 'intro' | 'deload';

const kinds: readonly string[] = ['normal', 'intro', 'deload'];

const isObject = (value: unknown): value is Record<string, unknown> =>
  typeof value === 'object' && value !== null && !Array.isArray(value);

export function weekKindOf(week: unknown): WeekKind {
  if (!isObject(week)) return 'normal';
  if (typeof week['kind'] === 'string' && kinds.includes(week['kind']))
    return week['kind'] as WeekKind;
  const label = typeof week['label'] === 'string' ? week['label'] : '';
  if (/deload/i.test(label)) return 'deload';
  if (/\bintro\b/i.test(label)) return 'intro';
  return 'normal';
}

/** The weeks of a program document, from 1, with their label and effective kind. */
export function programWeeks(
  document: Record<string, unknown> | undefined,
): { week: number; label?: string; kind: WeekKind }[] {
  const weeks = Array.isArray(document?.['weeks']) ? document['weeks'] : [];
  return weeks.map((week: unknown, index) => {
    const label = isObject(week) && typeof week['label'] === 'string' ? week['label'] : undefined;
    return { week: index + 1, ...(label !== undefined && { label }), kind: weekKindOf(week) };
  });
}
