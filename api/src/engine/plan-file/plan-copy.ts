import { backupToBatch, type Batch } from '../backup/backup-to-rows.js';
import { BACKUP_FORMAT, BACKUP_VERSION, type AppBackup } from '../backup/backup-format.js';
import type { PlanFile } from './plan-file.js';

/** Row ids are at most this long (`rowId` of the model, the `id` check of the tables). */
const MAX_ID = 200;

/** The prefix of the plan, program, routine and folder ids in a share's snapshot (ADR 0004). */
export const shareIdPrefix = (slug: string): string => `s.${slug}.`;

const prefixed = (prefix: string, id: string): string =>
  id.startsWith(prefix) ? id : `${prefix}${id}`.slice(0, MAX_ID);

/**
 * The plan with its program, routines and folders under new ids that start with `prefix`. Slots and
 * exercises keep theirs. Taking the plan in then never overwrites what the taker had under the
 * plan's own ids (the same built-in program, the author's original), and taking it in again
 * updates the copy made the first time.
 */
export function rekeyPlan(plan: PlanFile, prefix: string): PlanFile {
  const id = (value: string) => prefixed(prefix, value);
  return {
    ...plan,
    ...(plan.routines === undefined
      ? {}
      : {
          routines: plan.routines.map((entry) => ({
            ...entry,
            routine: { ...entry.routine, id: id(entry.routine.id) },
            ...(entry.folderId === undefined ? {} : { folderId: id(entry.folderId) }),
          })),
        }),
    ...(plan.routineFolders === undefined
      ? {}
      : {
          routineFolders: plan.routineFolders.map((folder) => ({ ...folder, id: id(folder.id) })),
        }),
    ...(plan.programs === undefined
      ? {}
      : {
          programs: plan.programs.map((entry) => ({
            program: { ...entry.program, id: id(entry.program.id) },
          })),
        }),
  };
}

export interface CopyPlace {
  /** The moment of the copy: the rows' time and the routines' made and edited time. */
  at: string;
  /** Exercises the account has already; those stay as they are. */
  knownExercises: ReadonlySet<string>;
  /** The first free place at the end of the routine list and of the folder list. */
  routineStart: number;
  folderStart: number;
}

/** What a plan adds to an account: the counts the taker is told. */
export interface CopyCounts {
  programs: number;
  routines: number;
  folders: number;
  exercises: number;
}

/**
 * The rows that take a plan into an account: new exercises only, programs and folders and routines
 * as the plan has them, routines and folders after the account's own. The program keeps the plan's
 * version as its original, so "reset" goes back to what was shared.
 */
export function planToBatch(
  plan: PlanFile,
  place: CopyPlace,
): { batch: Batch; counts: CopyCounts } {
  const exercises = plan.exercises.filter((exercise) => !place.knownExercises.has(exercise.id));
  const backup: AppBackup = {
    format: BACKUP_FORMAT,
    version: BACKUP_VERSION,
    exportedAt: place.at,
    settings: {},
    exercises,
    programs: (plan.programs ?? []).map((entry) => ({ program: entry.program })),
    routines: (plan.routines ?? []).map((entry) => ({
      ...entry,
      createdAt: place.at,
      updatedAt: place.at,
    })),
    routineFolders: plan.routineFolders ?? [],
    workouts: [],
    notes: [],
    progressResets: {},
    gyms: [],
  };
  const batch = backupToBatch(backup);
  const shift = (rows: Batch['routines'], by: number) =>
    (rows ?? []).map((row) => ({
      ...row,
      data: { ...row.data, sort_order: Number(row.data['sort_order'] ?? 0) + by },
    }));
  batch.routines = shift(batch.routines, place.routineStart);
  batch.routine_folders = shift(batch.routine_folders, place.folderStart);
  return {
    batch,
    counts: {
      programs: backup.programs.length,
      routines: backup.routines.length,
      folders: backup.routineFolders?.length ?? 0,
      exercises: exercises.length,
    },
  };
}
