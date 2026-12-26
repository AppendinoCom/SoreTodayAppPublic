import type { PlanChange, ProgramUpdate } from '../../../api/types';
import { effortName, showEffort } from '../../../prefs/effort';
import type { EffortScale } from '../../../prefs/appPrefs';
import { t } from '../../../text/text';

type Value = PlanChange['from'][number];

/** Weeks of a program in few words: `1–3, 5`. */
export function weekRanges(weeks: readonly number[]): string {
  const ranges: [number, number][] = [];
  for (const week of weeks) {
    const last = ranges.at(-1);
    if (last && week === last[1] + 1) last[1] = week;
    else ranges.push([week, week]);
  }
  return ranges.map(([from, to]) => (from === to ? `${from}` : `${from}–${to}`)).join(', ');
}

/** When something is so; nothing in a program that is one week repeated. */
export function weeksText(weeks: readonly number[], weekCount: number): string | null {
  if (weekCount <= 1) return null;
  if (weeks.length === weekCount) return t('Every week');
  return t('{count, plural, =1{Week {weeks}} other{Weeks {weeks}}}', {
    count: weeks.length,
    weeks: weekRanges(weeks),
  });
}

/** One value per set, `–` for a set without a target; the same for every set is said once. */
function valuesText(values: readonly Value[], isShortened = true): string {
  const words = values.map((value) => String(value ?? '–'));
  if (words.length === 0) return '–';
  return isShortened && new Set(words).size === 1 ? words[0]! : words.join(', ');
}

/** What is told without what it said before. */
const SAID: Partial<Record<PlanChange['field'], string>> = {
  added: t('Added'),
  removed: t('Removed'),
  technique: t('Last-set technique changes'),
  substitutions: t('Substitutions change'),
  note: t('The note is reworded'),
  other: t('Order, superset or logging changes'),
};

/** What of an exercise reads differently, in the words of the app. */
export function changeText({ field, from, to }: PlanChange, scale: EffortScale): string {
  // A value said once for all sets would hide that there are more of them.
  const hasMoreSets = from.length > 0 && to.length > 0 && from.length !== to.length;
  const fromTo = (what: string) =>
    `${what} ${valuesText(from, !hasMoreSets)} → ${valuesText(to, !hasMoreSets)}`;
  const effort = (values: readonly Value[]) =>
    valuesText(
      values.map((value) => (typeof value === 'number' ? showEffort(value, scale) : null)),
      false,
    );
  switch (field) {
    case 'exercise':
      return t('Replaced by {exercise}', { exercise: to[0] });
    case 'reps':
      return fromTo(t('Reps'));
    case 'effort':
      return `${effortName(scale)} ${effort(from)} → ${effort(to)}`;
    case 'percent':
      return fromTo(t('% of 1RM'));
    case 'warmups':
      return from[0] === to[0] ? t('Warm-up sets change') : fromTo(t('Warm-ups'));
    case 'rest': {
      const isSaid = from.length > 0 && to.length > 0 && from[0] !== to[0];
      return isSaid ? fromTo(t('Rest')) : t('Rest changes');
    }
    default:
      return SAID[field] ?? '';
  }
}

export interface ChangedExercise {
  slotId: string;
  name: string;
  changes: PlanChange[];
}

export interface ChangedDay {
  name: string;
  exercises: ChangedExercise[];
}

/** The changes by day and exercise. Those of a note are told once for all of them. */
export function changedDays(changes: readonly PlanChange[]): ChangedDay[] {
  const days: ChangedDay[] = [];
  for (const change of changes) {
    if (change.field === 'note') continue;
    let day = days.find(({ name }) => name === change.day_name);
    if (!day) days.push((day = { name: change.day_name, exercises: [] }));
    const exercise = day.exercises.find(({ slotId }) => slotId === change.slot_id);
    if (exercise) exercise.changes.push(change);
    else day.exercises.push({ slotId: change.slot_id, name: change.exercise, changes: [change] });
  }
  return days;
}

/** What is told once for all exercises: their notes, their videos and their names. */
export function asideLines(
  { changes, new_videos: videos, renames }: ProgramUpdate,
  left: ReadonlySet<string>,
): string[] {
  const notes = new Set(
    changes.flatMap(({ field, slot_id }) =>
      field === 'note' && !left.has(slot_id) ? slot_id : [],
    ),
  ).size;
  const reworded = t(
    '{count, plural, one{The note on {count} exercise is reworded.} other{The notes on {count} exercises are reworded.}}',
    { count: notes },
  );
  const refilmed = t(
    '{count, plural, one{The video of {count} exercise changes.} other{The videos of {count} exercises change.}}',
    { count: videos },
  );
  return [
    ...(notes > 0 ? [reworded] : []),
    ...(videos > 0 ? [refilmed] : []),
    ...renames.map(({ from, to }) => t('{from} is now called {to}.', { from, to })),
  ];
}

const KEPT_SWAPS = t('Exercises you swapped stay and get the new sets.');

/** What an update leaves alone, or that it does not. */
export const STAYS: Record<ProgramUpdate['kind'], string> = {
  plain: `${t('Logged workouts, your notes and videos you set stay.')} ${KEPT_SWAPS}`,
  keepsEdits: `${t(
    'Your own changes to this plan stay. So do logged workouts, your notes and videos you set.',
  )} ${KEPT_SWAPS}`,
  losesEdits: t(
    'Your copy and the new version cannot be combined. Updating replaces your own changes to the plan. Logged workouts, your notes, videos you set and swaps of exercises that are still in the plan stay.',
  ),
};

export const versionsText = ({ from_version: from, version }: ProgramUpdate): string =>
  from === null
    ? t('Version {version}', { version })
    : t('Version {from} → {version}', { from, version });
