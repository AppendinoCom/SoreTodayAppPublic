import { instantNow, writeThrough, type RowWriter } from '../../db/row-writer.js';
import type { UserTransaction } from '../../db/user-scope.js';
import {
  copyOfFolderRoutine,
  copyOfRoutineFolder,
  exercisesOfRoutine,
} from '../../engine/catalog/folder-copy.js';
import { ownershipOf } from '../../engine/catalog/owned-offers.js';
import { withPinnedDefaults, type KnownExercise } from '../../engine/catalog/pinned-defaults.js';
import type { PlanOffer } from '../../engine/catalog/plan-offer.js';
import { ownStarterProgram, ownStarterRoutine } from '../../engine/catalog/starter-plans.js';
import { planToBatch } from '../../engine/plan-file/plan-copy.js';
import { PLAN_FORMAT, PLAN_VERSION, type PlanFile } from '../../engine/plan-file/plan-file.js';
import type { FormerExercises } from '../../engine/plan-update/former-exercises.js';
import { planOf } from '../../engine/plan-update/plan.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import { rowsOfBatch } from '../../model/batch-rows.js';
import { ApiError } from '../../plugins/api-error.js';
import type { PlanCatalogRepository } from './plan-catalog.repository.js';
import { moveFormerIds } from './updates/former-id-move.js';
import { updateExerciseOf, type UpdatesRepository } from './updates/updates.repository.js';

/** What adding a ready-made plan did, and where it is now. */
export interface PlanAdded {
  /** `started`: the lifter followed no program and follows this one now. */
  outcome: 'added' | 'started' | 'already_owned';
  program_id: string | null;
  folder_id: string | null;
  routine_ids: string[];
  /** How many exercises the lifter did not have. */
  exercises: number;
}

export interface AddPlanDeps {
  writer: RowWriter;
  repository: PlanCatalogRepository;
  updates: UpdatesRepository;
  /** What earlier versions of the plans said about their exercises. */
  former: FormerExercises;
  /** Makes the program the one the lifter follows, inside the transaction. */
  startProgram(trx: UserTransaction, userId: string, programId: string): Promise<void>;
  now: () => Date;
  newId: () => string;
}

type Named = JsonRecord & { id: string; name: string };

/** What a plan brings, before it is written. */
interface Copy {
  /** The exercises it needs; the lifter's own of them stay as they are. */
  exercises: JsonRecord[];
  program?: Named;
  folder?: { id: string; name: string };
  routines?: Named[];
}

const exercisesOf = (program: JsonRecord): JsonRecord[] =>
  Array.isArray(program['exercises']) ? program['exercises'].filter(isRecord) : [];

const withoutExercises = (program: JsonRecord): Named => {
  const document: Named = { ...program, id: String(program['id']), name: String(program['name']) };
  delete document['exercises'];
  return document;
};

/** The copy of a plan that is no program under an id of its own; see the engine for the rules. */
async function copyOf(
  deps: AddPlanDeps,
  trx: UserTransaction,
  { form, program }: PlanOffer,
  dayId: string | undefined,
): Promise<Copy> {
  const { newId } = deps;
  if (form === 'starter_program')
    return { exercises: [], program: ownStarterProgram(program, newId) };
  if (form === 'starter_routine')
    return { exercises: [], routines: [ownStarterRoutine(program, newId)] };
  const places = await deps.repository.places(trx);
  if (dayId === undefined)
    return {
      exercises: exercisesOf(program),
      ...copyOfRoutineFolder(program, places.folderNames, newId),
    };
  const routine = copyOfFolderRoutine(program, dayId, places.looseRoutineNames, newId);
  if (routine === null) throw new ApiError(404, 'not_found', 'The folder has no such routine');
  return { exercises: exercisesOfRoutine(routine, program), routines: [routine] };
}

/** The copy in the format of a plan file, which is what the rows are made of. */
function planFileOf({ exercises, program, folder, routines }: Copy, at: string): PlanFile {
  const filed = routines?.map((routine) => ({
    ...{ routine, createdAt: at, updatedAt: at },
    ...(folder !== undefined && { folderId: folder.id }),
  }));
  return {
    ...{ format: PLAN_FORMAT, version: PLAN_VERSION, exportedAt: at },
    kind: program === undefined ? 'routines' : 'program',
    exercises,
    ...(program !== undefined && { programs: [{ program }] }),
    ...(folder !== undefined && { routineFolders: [folder] }),
    ...(filed !== undefined && { routines: filed }),
  } as unknown as PlanFile;
}

/** Writes the copy after what the lifter has; `isOwn`: a program with no version to go back to. */
async function write(
  deps: AddPlanDeps,
  trx: UserTransaction,
  userId: string,
  copy: Copy,
  { known, isOwn }: { known: ReadonlyMap<string, KnownExercise>; isOwn: boolean },
): Promise<PlanAdded> {
  const { folderStart, routineStart } = await deps.repository.places(trx);
  const at = instantNow(deps.now);
  const { batch, counts } = planToBatch(planFileOf(copy, at), {
    ...{ at, routineStart, folderStart },
    knownExercises: new Set(known.keys()),
  });
  if (isOwn) for (const row of batch.programs ?? []) row.data = { ...row.data, original: null };
  await writeThrough(deps.writer, trx, userId, rowsOfBatch(batch));
  return {
    outcome: 'added',
    program_id: batch.programs?.[0]?.id ?? null,
    folder_id: batch.routine_folders?.[0]?.id ?? null,
    routine_ids: (batch.routines ?? []).map((row) => row.id),
    exercises: counts.exercises,
  };
}

/**
 * Adds a plan as the app does (`BuiltInProgramService`, `BuiltInRoutineService`): a program under
 * its own id and only once, everything else as a copy with new ids. The exercises the lifter has
 * stay as they are; where the plan says otherwise about one, its slots say so themselves. A lifter
 * who follows no program starts the new one at once.
 */
export async function addPlan(
  deps: AddPlanDeps,
  trx: UserTransaction,
  userId: string,
  offer: PlanOffer,
  dayId?: string,
): Promise<PlanAdded> {
  if (dayId !== undefined && offer.form !== 'folder')
    throw new ApiError(400, 'not_a_folder', 'Only a folder of routines gives one of them');
  const { repository, former } = deps;
  if (offer.form === 'program') {
    const { programId } = ownershipOf(offer, await repository.plans(trx));
    if (programId !== null) {
      const kept = { folder_id: null, routine_ids: [], exercises: 0 };
      return { outcome: 'already_owned', program_id: programId, ...kept };
    }
  }
  const ids = exercisesOf(offer.program).map((exercise) => String(exercise['id']));
  const known = await repository.exercises(trx, ids);
  const copy =
    offer.form === 'program'
      ? {
          exercises: exercisesOf(offer.program),
          program: withoutExercises(withPinnedDefaults(offer.program, known)),
        }
      : await copyOf(deps, trx, offer, dayId);
  const isOwn = offer.form === 'starter_program';
  // Asked before the write: the run of a program deleted earlier would count as followed after it.
  const isFollowingAnother = await repository.followsProgram(trx);
  const before = await deps.updates.exercises(trx);
  const added = await write(deps, trx, userId, copy, { known, isOwn });
  // What was logged under a former id of one of its exercises is found under the one of today.
  await moveFormerIds(deps, trx, userId, {
    brought: planOf({ ...offer.program, exercises: copy.exercises }),
    known: new Map(before.map((row) => [row.id, updateExerciseOf(row)])),
    former,
  });
  if (added.program_id === null || isFollowingAnother) return added;
  await deps.startProgram(trx, userId, added.program_id);
  return { ...added, outcome: 'started' };
}
