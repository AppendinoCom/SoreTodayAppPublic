import { shownExerciseName } from '../catalog/shownExercises';
import type { PublicExercise, PublicShare, SlotDocument } from '../api/types';
import { muscleWord } from '../catalog/shownWords';
import { percentWords } from '../editor/percent';
import { weekName } from '../editor/planUnit';
import { describeSets } from '../editor/sets';
import { formatDaysAWeek } from '../lib/format';
import { countOfDays, countOfExercises, countOfRoutines, countOfWeeks } from '../text/counts';
import { language, t } from '../text/text';

export interface PreviewRow {
  id: string;
  name: string;
  /** "3 × 8-10 · 75% 1RM · RIR 2 · 120s rest", as the routine editor says it. */
  sets: string;
  muscles: string;
}

export interface PreviewDay {
  id: string;
  name: string;
  rows: PreviewRow[];
}

export interface PlanPreview {
  days: PreviewDay[];
  /** Week labels of a program; empty for routines. */
  weeks: string[];
}

type Loose = Record<string, unknown>;

const objects = (value: unknown): Loose[] =>
  Array.isArray(value)
    ? value.filter((item): item is Loose => item !== null && typeof item === 'object')
    : [];

const text = (value: unknown, fallback: string): string =>
  typeof value === 'string' && value.trim() !== '' ? value : fallback;

/** The muscles of a plan as they are shown; English keeps them as the server writes them. */
export const shownMuscles = (muscles: readonly string[]): string[] =>
  muscles.map((muscle) => (language() === 'en' ? muscle : muscleWord(muscle)));

function rowOf(slot: Loose, index: number, exercises: Record<string, PublicExercise>): PreviewRow {
  const id = text(slot['exercise'], '');
  const exercise = exercises[id];
  return {
    id: text(slot['id'], String(index)),
    name: exercise
      ? shownExerciseName(id, exercise.name)
      : text(slot['title'], '') || t('Exercise'),
    // What it weighs is the reader's own; a link has only the share and whose maximum it is.
    sets: describeSets(
      slot as SlotDocument,
      'rir',
      percentWords({ nameOf: (other) => exercises[other]?.name }),
    ),
    muscles: shownMuscles(exercise?.primary_muscles ?? []).join(', '),
  };
}

function dayOf(day: Loose, index: number, exercises: Record<string, PublicExercise>): PreviewDay {
  return {
    id: text(day['id'], String(index)),
    name: text(day['name'], t('Day {day}', { day: index + 1 })),
    rows: objects(day['slots']).map((slot, i) => rowOf(slot, i, exercises)),
  };
}

/** What the public page shows of a shared plan: its days (or routines) and a program's weeks. */
export function planPreviewOf(share: Pick<PublicShare, 'plan' | 'exercises'>): PlanPreview {
  const program = objects(share.plan.programs)[0]?.['program'] as Loose | undefined;
  const days =
    program !== undefined
      ? objects(program['days'])
      : objects(share.plan.routines).map((entry) => entry['routine'] as Loose);
  const weeks =
    program === undefined
      ? []
      : objects(program['weeks']).map((week, index) =>
          text(week['label'], weekName('Week', index + 1)),
        );
  return {
    days: days.map((day, index) => dayOf(day ?? {}, index, share.exercises)),
    weeks,
  };
}

/**
 * "Program · 4 days a week · 12 weeks · 22 exercises" or "Routines · 2 routines · 9 exercises". A
 * snapshot from before the days a week were counted says the days the program has.
 */
export function describeShare(share: {
  kind: 'program' | 'routines';
  summary: Pick<PublicShare['summary'], 'days' | 'days_per_week' | 'weeks' | 'exercises'>;
}): string {
  const { days, days_per_week: perWeek, weeks, exercises } = share.summary;
  const parts =
    share.kind === 'program'
      ? [
          t('Program'),
          perWeek ? formatDaysAWeek(perWeek) : countOfDays(days),
          ...(weeks > 0 ? [countOfWeeks(weeks)] : []),
        ]
      : [t('Routines'), countOfRoutines(days)];
  return [...parts, countOfExercises(exercises)].join(' · ');
}
