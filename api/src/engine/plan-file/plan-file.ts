import type {
  BackupExercise,
  BackupProgram,
  BackupRoutine,
  BackupRoutineFolder,
  JsonObject,
} from '../backup/backup-format.js';
import { BACKUP_FORMAT } from '../backup/backup-format.js';

/**
 * The plan file of the app (`app/lib/domain/export/plan_file.dart`, format `soretoday.plan`): routines
 * or one program to hand to someone, without anything the lifter did. Routines and programs are in
 * the shapes of a backup. A shared plan (ADR 0004) is such a file.
 */
export const PLAN_FORMAT = 'soretoday.plan';
/** Raise it only when an older app could no longer read what this one writes. */
export const PLAN_VERSION = 1;

/** Ids of the app's bundled exercise library; a plan never brings those, every app has them. */
export const LIBRARY_ID_PREFIX = 'lib.';

export type PlanKind = 'routines' | 'program';

export interface PlanFile {
  format: typeof PLAN_FORMAT;
  kind: PlanKind;
  version: number;
  exportedAt: string;
  /** The program's name, the one routine's, or what a share is called. */
  name?: string;
  /** Exercises the plan uses that are not in the bundled library. */
  exercises: BackupExercise[];
  routines?: BackupRoutine[];
  /**
   * The folders the routines are filed in (`folderId`), as a backup has them. Added for a shared
   * folder; an app that does not know it takes the routines in without a folder.
   */
  routineFolders?: BackupRoutineFolder[];
  /** Programs without their run, changes and original. */
  programs?: BackupProgram[];
}

/** Why a document is not a plan this server takes in; the app has the same four. */
export type PlanProblem = 'not_a_plan' | 'is_backup' | 'newer_version' | 'damaged';

export class PlanFileError extends Error {
  constructor(readonly problem: PlanProblem) {
    super(`Not a plan file this server reads (${problem})`);
    this.name = 'PlanFileError';
  }
}

const isObject = (value: unknown): value is Record<string, unknown> =>
  value !== null && typeof value === 'object' && !Array.isArray(value);

const isText = (value: unknown): value is string => typeof value === 'string' && value !== '';

function objects(value: unknown): Record<string, unknown>[] {
  if (value === undefined || value === null) return [];
  if (!Array.isArray(value) || !value.every(isObject)) throw new PlanFileError('damaged');
  return value;
}

function exerciseOf(value: Record<string, unknown>): BackupExercise {
  if (!isText(value['id']) || typeof value['name'] !== 'string') throw new PlanFileError('damaged');
  return value as unknown as BackupExercise;
}

function routineOf(value: Record<string, unknown>): BackupRoutine {
  const routine = value['routine'];
  if (!isObject(routine) || !isText(routine['id']) || typeof routine['name'] !== 'string')
    throw new PlanFileError('damaged');
  if (routine['slots'] !== undefined && !Array.isArray(routine['slots']))
    throw new PlanFileError('damaged');
  const { createdAt, updatedAt, folderId } = value;
  if (typeof createdAt !== 'string' || typeof updatedAt !== 'string')
    throw new PlanFileError('damaged');
  return {
    routine: routine as JsonObject & { id: string; name: string },
    createdAt,
    updatedAt,
    ...(isText(folderId) ? { folderId } : {}),
  };
}

function programOf(value: Record<string, unknown>): BackupProgram {
  const program = value['program'];
  if (!isObject(program) || !isText(program['id']) || typeof program['name'] !== 'string')
    throw new PlanFileError('damaged');
  if (!Array.isArray(program['days'])) throw new PlanFileError('damaged');
  // Only the plan comes in, whatever else a file may carry (as the app reads it).
  return { program: program as JsonObject & { id: string; name: string } };
}

function folderOf(value: Record<string, unknown>): BackupRoutineFolder {
  if (!isText(value['id']) || typeof value['name'] !== 'string') throw new PlanFileError('damaged');
  return { id: value['id'], name: value['name'] };
}

function checkHeader(json: unknown): Record<string, unknown> & { kind: PlanKind } {
  if (isObject(json) && json['format'] === BACKUP_FORMAT) throw new PlanFileError('is_backup');
  if (!isObject(json) || json['format'] !== PLAN_FORMAT) throw new PlanFileError('not_a_plan');
  const version = json['version'];
  if (typeof version !== 'number' || !Number.isInteger(version) || version < 1)
    throw new PlanFileError('damaged');
  if (version > PLAN_VERSION) throw new PlanFileError('newer_version');
  if (json['kind'] !== 'routines' && json['kind'] !== 'program') throw new PlanFileError('damaged');
  if (typeof json['exportedAt'] !== 'string') throw new PlanFileError('damaged');
  return json as Record<string, unknown> & { kind: PlanKind };
}

/**
 * Reads a plan file the way the app does (`decodePlanFile`): the header first, then the parts;
 * library exercises in it are dropped. Throws {@link PlanFileError}.
 */
export function decodePlanFile(json: unknown): PlanFile {
  const file = checkHeader(json);
  const routines = objects(file['routines']).map(routineOf);
  const programs = objects(file['programs']).map(programOf);
  const folders = objects(file['routineFolders']).map(folderOf);
  const name = file['name'];
  return {
    format: PLAN_FORMAT,
    kind: file.kind,
    version: PLAN_VERSION,
    exportedAt: file['exportedAt'] as string,
    ...(typeof name === 'string' ? { name } : {}),
    exercises: objects(file['exercises'])
      .map(exerciseOf)
      .filter((exercise) => !exercise.id.startsWith(LIBRARY_ID_PREFIX)),
    ...(routines.length > 0 ? { routines } : {}),
    ...(folders.length > 0 ? { routineFolders: folders } : {}),
    ...(programs.length > 0 ? { programs } : {}),
  };
}
