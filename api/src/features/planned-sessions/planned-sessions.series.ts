/** What a series needs of an item of the plan. */
interface Item {
  id: string;
  day: string;
  sort_order: number;
  document: unknown;
}

/**
 * A planned activity that repeats every week is stored once, as a template: an item whose
 * `document.activity.repeat` is `{ every: 'week', until? }`, on the day the series starts. Each
 * week it falls on (its weekday, from its day up to `until`) is an occurrence with the id
 * `<template id>@<YYYY-MM-DD>`. An occurrence is stored only once it is changed (skipped, moved,
 * started, done): then the item of that id stands for it, wherever its day now is. Reads lay the
 * series out; the template itself is never listed. The app does the same (`activity_series.dart`).
 */

type Doc = Record<string, unknown>;

/** The id of the occurrence of the series `templateId` on `day`. */
export const occurrenceId = (templateId: string, day: string) => `${templateId}@${day}`;

/** Whether `session` is the template of a series. */
export function isTemplate(session: Item): boolean {
  const activity = (session.document as Doc | undefined)?.['activity'] as Doc | undefined;
  const repeat = activity?.['repeat'] as Doc | undefined;
  return repeat?.['every'] === 'week';
}

const dayMs = 86_400_000;
const toDate = (day: string) => new Date(`${day}T00:00:00Z`);
const toDay = (date: Date) => date.toISOString().slice(0, 10);

/** The days from `from` to `to` (both counted) the series `template` falls on. */
export function seriesDays(template: Item, from: string, to: string): string[] {
  const activity = (template.document as Doc)['activity'] as Doc;
  const until = ((activity['repeat'] as Doc)['until'] as string | undefined) ?? null;
  const start = toDate(template.day);
  let day = toDate(from < template.day ? template.day : from);
  const gap = (start.getUTCDay() - day.getUTCDay() + 7) % 7;
  day = new Date(day.getTime() + gap * dayMs);
  const days: string[] = [];
  for (; toDay(day) <= to; day = new Date(day.getTime() + 7 * dayMs)) {
    if (until !== null && toDay(day) > until) break;
    days.push(toDay(day));
  }
  return days;
}

/** The occurrence of `template` on `day`, as the template has it. */
export function occurrenceOf<T extends Item>(template: T, day: string): T {
  const document = template.document as Doc;
  const activity = { ...(document['activity'] as Doc) };
  delete activity['repeat'];
  return {
    ...template,
    id: occurrenceId(template.id, day),
    day,
    document: { ...document, seriesId: template.id, activity },
  };
}

/**
 * The items from `from` to `to` with series laid out: `stored` are the items of those days,
 * `templates` every series template, `changedIds` the ids of every occurrence stored on its own.
 */
export function withSeries<T extends Item>(
  stored: T[],
  templates: T[],
  changedIds: Set<string>,
  from: string,
  to: string,
): T[] {
  const laid = [
    ...stored.filter((s) => !isTemplate(s)),
    ...templates.flatMap((t) =>
      seriesDays(t, from, to)
        .filter((day) => !changedIds.has(occurrenceId(t.id, day)))
        .map((day) => occurrenceOf(t, day)),
    ),
  ];
  return laid.sort(
    (a, b) => a.day.localeCompare(b.day) || a.sort_order - b.sort_order || a.id.localeCompare(b.id),
  );
}
