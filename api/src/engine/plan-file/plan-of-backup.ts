import type {
  AppBackup,
  BackupExercise,
  BackupRoutine,
  JsonObject,
} from '../backup/backup-format.js';
import { PLAN_FORMAT, PLAN_VERSION, type PlanFile } from './plan-file.js';

/** What to put in a plan of routines: some routines, or a whole folder. */
export type RoutinesSource = { routineIds: readonly string[] } | { folderId: string };

/** Thrown when what a plan should hold is not in the lifter's data (gone, or never there). */
export class NothingToPlanError extends Error {
  constructor() {
    super('Nothing to put in the plan');
    this.name = 'NothingToPlanError';
  }
}

const strings = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : [];

const objects = (value: unknown): JsonObject[] =>
  Array.isArray(value)
    ? value.filter(
        (item): item is JsonObject =>
          item !== null && typeof item === 'object' && !Array.isArray(item),
      )
    : [];

/** The exercise ids a routine (or a program day) names: each slot's and its substitutes. */
export function routineExerciseIds(routine: JsonObject): string[] {
  return objects(routine['slots']).flatMap((slot) => [
    ...(typeof slot['exercise'] === 'string' ? [slot['exercise']] : []),
    ...strings(slot['subs']),
  ]);
}

/** The exercise ids a program names: its days' and those its weeks swap in. */
export function programExerciseIds(program: JsonObject): string[] {
  const days = objects(program['days']).flatMap(routineExerciseIds);
  const weeks = objects(program['weeks']).flatMap((week) => {
    const patches = week['patches'];
    if (patches === null || typeof patches !== 'object' || Array.isArray(patches)) return [];
    return Object.values(patches).flatMap((patch) => {
      if (patch === null || typeof patch !== 'object' || Array.isArray(patch)) return [];
      return [
        ...(typeof patch['exercise'] === 'string' ? [patch['exercise']] : []),
        ...strings(patch['subs']),
      ];
    });
  });
  return [...days, ...weeks];
}

/**
 * The exercises of `ids` out of `catalogue` that are not the library's, with the substitutes they
 * name, each once (the app's `_usedExercises`).
 */
export function usedExercises(
  ids: Iterable<string>,
  catalogue: readonly BackupExercise[],
): BackupExercise[] {
  const byId = new Map(catalogue.map((exercise) => [exercise.id, exercise]));
  const used = new Map<string, BackupExercise>();
  const add = (id: string, withSubstitutes: boolean) => {
    const exercise = byId.get(id);
    if (exercise === undefined || used.has(id) || exercise.source === 'library') return;
    used.set(id, exercise);
    if (!withSubstitutes) return;
    for (const sub of exercise.subs ?? []) add(sub, false);
  };
  for (const id of ids) add(id, true);
  return [...used.values()];
}

/** A plan of the program `programId` as the lifter has edited it (the app's `programPlan`). */
export function programPlan(backup: AppBackup, programId: string, at: string): PlanFile {
  const entry = backup.programs.find((program) => program.program.id === programId);
  if (entry === undefined) throw new NothingToPlanError();
  return {
    format: PLAN_FORMAT,
    kind: 'program',
    version: PLAN_VERSION,
    exportedAt: at,
    name: entry.program.name,
    exercises: usedExercises(programExerciseIds(entry.program), backup.exercises),
    programs: [{ program: entry.program }],
  };
}

/**
 * A plan of routines in the lifter's order (the app's `routinesPlan`). A folder's plan carries the
 * folder and is named after it; routines picked one by one go without a folder.
 */
export function routinesPlan(backup: AppBackup, source: RoutinesSource, at: string): PlanFile {
  const folder =
    'folderId' in source
      ? (backup.routineFolders ?? []).find((entry) => entry.id === source.folderId)
      : undefined;
  if ('folderId' in source && folder === undefined) throw new NothingToPlanError();
  const picked = new Set('routineIds' in source ? source.routineIds : []);
  const routines: BackupRoutine[] = backup.routines
    .filter((entry) =>
      folder === undefined ? picked.has(entry.routine.id) : entry.folderId === folder.id,
    )
    .map(({ routine, createdAt, updatedAt }) => ({
      routine,
      createdAt,
      updatedAt,
      ...(folder === undefined ? {} : { folderId: folder.id }),
    }));
  if (routines.length === 0) throw new NothingToPlanError();
  const name = folder?.name ?? (routines.length === 1 ? routines[0]?.routine.name : undefined);
  return {
    format: PLAN_FORMAT,
    kind: 'routines',
    version: PLAN_VERSION,
    exportedAt: at,
    ...(name === undefined ? {} : { name }),
    exercises: usedExercises(
      routines.flatMap((entry) => routineExerciseIds(entry.routine)),
      backup.exercises,
    ),
    routines,
    ...(folder === undefined ? {} : { routineFolders: [folder] }),
  };
}
