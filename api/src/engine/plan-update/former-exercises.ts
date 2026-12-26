import { isRecord, records, type JsonRecord } from '../plan/program-day.js';
import { sameJson } from '../plan/slot-sets.js';

/** Ids of today by the ids they had: an exercise that was there under two spellings is one now. */
export type FormerIds = ReadonlyMap<string, string>;

/** What of an exercise a newer version of a program brings along. */
export const EXERCISE_FIELDS = ['name', 'video', 'note', 'subs'] as const;
export type ExerciseField = (typeof EXERCISE_FIELDS)[number];

/** An exercise as an update reads it: one of the lifter's, or one a program brings. */
export interface UpdateExercise {
  id: string;
  name: string;
  video: string | null;
  note: string | null;
  subs: string[];
  equipment: string[];
  source: 'library' | 'program' | 'own';
}

const textOf = (value: unknown): string | null => (typeof value === 'string' ? value : null);
const textsOf = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((each) => typeof each === 'string') : [];

function sourceOf(exercise: JsonRecord): UpdateExercise['source'] {
  if (exercise['source'] === 'library') return 'library';
  return exercise['custom'] === true || exercise['source'] === 'own' ? 'own' : 'program';
}

/** The exercises a program document brings. */
export const exercisesIn = (program: JsonRecord): UpdateExercise[] =>
  records(program['exercises']).map((exercise) => ({
    id: String(exercise['id']),
    name: textOf(exercise['name']) ?? '',
    video: textOf(exercise['video']),
    note: textOf(exercise['note']),
    subs: textsOf(exercise['subs']),
    equipment: textsOf(exercise['equipment']),
    source: sourceOf(exercise),
  }));

/** Substitutions with the ids of today, each once and never the exercise itself. */
export function substitutionsOfToday(
  subs: readonly unknown[],
  ids: FormerIds,
  of: unknown,
): string[] {
  const today = (id: unknown): unknown => (typeof id === 'string' ? (ids.get(id) ?? id) : id);
  const self = today(of);
  return [...new Set(textsOf(subs).map((id) => String(today(id))))].filter((id) => id !== self);
}

/**
 * What the programs of the app said about their exercises in earlier versions and no longer do,
 * and where they had them (the app's `FormerExercises`, from `former_exercises.json`). A stored
 * value found here is one the app brought and nobody changed; any other is the lifter's.
 */
export interface FormerExercises {
  /** The id an exercise has today by each it had. */
  ids: FormerIds;
  /** The former ids of these exercises. */
  idsBefore(exerciseIds: Iterable<string>): FormerIds;
  /**
   * The slots a program had in earlier versions and no longer does, also under the ids their
   * exercises have today.
   */
  slotsBefore(programId: string): ReadonlySet<string>;
  /** Whether an earlier version said this about the exercise. */
  hasSaid(exerciseId: string, field: ExerciseField, value: unknown): boolean;
}

/** What the files of all collections say, together. */
export function formerExercisesOf(files: readonly JsonRecord[]): FormerExercises {
  const entries = files.flatMap((file) =>
    Object.entries(file).flatMap(([id, value]) =>
      id !== 'slots' && isRecord(value) ? [[id, value] as const] : [],
    ),
  );
  const ids = new Map(
    entries.flatMap(([id, { ids: old }]) => textsOf(old).map((each) => [each, id])),
  );
  const valuesOf = (exerciseId: string, field: ExerciseField): unknown[] =>
    entries.flatMap(([id, { [field]: values }]) =>
      id === exerciseId && Array.isArray(values) ? (values as unknown[]) : [],
    );
  return {
    ids,
    idsBefore: (exerciseIds) => {
      const today = new Set(exerciseIds);
      return new Map([...ids].filter(([, now]) => today.has(now)));
    },
    slotsBefore: (programId) => {
      const slots = files.flatMap(({ slots: byProgram }) =>
        isRecord(byProgram) ? textsOf(byProgram[programId]) : [],
      );
      const underToday = slots.flatMap((slot) => {
        const [day, exercise, more] = slot.split('.');
        if (exercise === undefined || more !== undefined) return [];
        return [`${day}.${ids.get(exercise) ?? exercise}`];
      });
      return new Set([...slots, ...underToday]);
    },
    hasSaid: (exerciseId, field, value) => {
      // Substitutions are the same under former ids as under those of today.
      const today = (each: unknown): unknown =>
        field === 'subs' && ids.size > 0 && Array.isArray(each)
          ? substitutionsOfToday(each, ids, exerciseId)
          : each;
      return valuesOf(exerciseId, field).some((each) => sameJson(today(each), today(value)));
    },
  };
}

export const NO_FORMER_EXERCISES: FormerExercises = formerExercisesOf([]);
