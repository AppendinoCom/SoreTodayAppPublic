import { deletedRow, liveRow, writeMoment, writeThrough } from '../../../db/row-writer.js';
import type { UserScope, UserTransaction } from '../../../db/user-scope.js';
import { ownershipOf } from '../../../engine/catalog/owned-offers.js';
import type { PlanOffer } from '../../../engine/catalog/plan-offer.js';
import { planToBatch } from '../../../engine/plan-file/plan-copy.js';
import type { PlanFile } from '../../../engine/plan-file/plan-file.js';
import type { FormerExercises } from '../../../engine/plan-update/former-exercises.js';
import { dayIn, documentOf, planOf, weeksIn } from '../../../engine/plan-update/plan.js';
import {
  planProgramUpdate,
  type ProgramUpdate,
  type ProgramUpdateKind,
} from '../../../engine/plan-update/program-update.js';
import { isNewerVersion } from '../../../engine/plan-update/program-version.js';
import type { Instant } from '../../../engine/sync/instant.js';
import { jsonEqual } from '../../../engine/sync/json-equal.js';
import type { IncomingRow, RowData } from '../../../engine/sync/rows.js';
import type { PlanCatalog } from '../../../library/plan-catalog.js';
import { rowsOfBatch } from '../../../model/batch-rows.js';
import { ROW_DATA } from '../../../model/rows.js';
import { ApiError } from '../../../plugins/api-error.js';
import type { PlanCatalogRepository } from '../plan-catalog.repository.js';
import { moveFormerIds, type FormerIdMoveDeps } from './former-id-move.js';
import { swapOf, updateExerciseOf, type Swap, type UpdateFacts } from './updates.repository.js';

/** A newer version of a ready-made program than the lifter's copy is. */
export interface AvailableUpdate {
  program_id: string;
  plan_id: string;
  version: string;
  /** Whether the lifter said to keep their version when this one was offered. */
  is_kept: boolean;
}

/** What the lifter does not want of an update; the app's `UpdateSelection`. */
export interface UpdateChoice {
  /** What they were told it does. */
  agreed: ProgramUpdateKind;
  left: string[];
  removed: string[];
}

export interface PlannedUpdate {
  offer: PlanOffer & { version: string };
  facts: UpdateFacts;
  update: ProgramUpdate<Swap>;
}

export interface ProgramUpdatesService {
  list(userId: string): Promise<AvailableUpdate[]>;
  /** What the newer version would do; null when the lifter has no such program, or none is newer. */
  preview(userId: string, programId: string): Promise<PlannedUpdate | null>;
  /** Null as in `preview`. */
  apply(
    userId: string,
    programId: string,
    choice: UpdateChoice,
  ): Promise<{ program_id: string; name: string } | null>;
}

export interface ProgramUpdatesDeps extends FormerIdMoveDeps {
  scope: UserScope;
  repository: Pick<PlanCatalogRepository, 'plans'>;
  catalog: PlanCatalog;
  isFor(userId: string): (offer: PlanOffer) => boolean;
  formerFor(userId: string): FormerExercises;
}

interface Offered {
  update: AvailableUpdate;
  offer: PlannedUpdate['offer'];
}

/** The programs of the lifter a newer version is there for (the app's `programUpdatesProvider`). */
async function available(
  { catalog, repository, updates, isFor }: ProgramUpdatesDeps,
  trx: UserTransaction,
  userId: string,
): Promise<Offered[]> {
  const plans = await repository.plans(trx);
  const { stored, kept } = await updates.versions(trx);
  return catalog.all.filter(isFor(userId)).flatMap((offer): Offered[] => {
    if (offer.form !== 'program') return [];
    const { programId } = ownershipOf(offer, plans);
    const { version } = offer;
    if (programId === null || version === null) return [];
    if (!isNewerVersion(version, stored.get(programId) ?? null)) return [];
    const is_kept = kept.get(programId) === version;
    const update = { program_id: programId, plan_id: offer.id, version, is_kept };
    return [{ update, offer: { ...offer, version } }];
  });
}

async function planned(
  deps: ProgramUpdatesDeps,
  trx: UserTransaction,
  userId: string,
  programId: string,
  selection?: Pick<UpdateChoice, 'left' | 'removed'>,
): Promise<PlannedUpdate | null> {
  const updates = await available(deps, trx, userId);
  const offer = updates.find(({ update }) => update.program_id === programId)?.offer;
  const facts = offer && (await deps.updates.facts(trx, programId));
  if (!offer || !facts) return null;
  const { program, run, swaps, exercises, others } = facts;
  const { document, original } = program.data;
  const update = planProgramUpdate<Swap>({
    stored: planOf(document),
    original: original && planOf(original),
    latest: planOf(offer.program),
    swaps: swaps.map(swapOf),
    known: new Map(exercises.map((row) => [row.id, updateExerciseOf(row)])),
    former: deps.formerFor(userId),
    others: others.map((each) => ({
      plan: planOf(each.program.data.document),
      swaps: each.swaps.map(swapOf),
    })),
    cycle: run?.data.cycle ?? 1,
    ...(selection && {
      selection: { left: new Set(selection.left), removed: new Set(selection.removed) },
    }),
  });
  return { offer, facts, update };
}

/** The exercises the lifter does not have, and what the ones they have say from now on. */
function exerciseRows({ offer, facts, update }: PlannedUpdate, at: Instant): IncomingRow[] {
  const stored = new Map(facts.exercises.map((row) => [row.id, row.data]));
  const { exercises } = planOf(offer.program);
  const { batch } = planToBatch({ exercises } as unknown as PlanFile, {
    ...{ at, routineStart: 0, folderStart: 0, knownExercises: new Set(stored.keys()) },
  });
  const refreshed = update.exercises.map(({ to }) =>
    liveRow('exercises', to.id, at, {
      ...stored.get(to.id)!,
      ...{ name: to.name, video_url: to.video, note: to.note },
      ...{ substitution_ids: to.subs, equipment: to.equipment },
    }),
  );
  return [...rowsOfBatch(batch), ...refreshed];
}

/** The swaps that are left with what they are now; the others go with their slot. */
function swapRows({ facts, update }: PlannedUpdate, at: Instant): IncomingRow[] {
  const left = new Map(update.swaps.map((swap) => [swap.id, swap]));
  return facts.swaps.flatMap(({ id, data }) => {
    const swap = left.get(id);
    if (swap === undefined) return [deletedRow('slot_changes', id, at)];
    const now = { ...data, slot_id: swap.slotId, patch: swap.patch };
    return jsonEqual(now, data) ? [] : [liveRow('slot_changes', id, at, now)];
  });
}

/** "Up next" follows the log again when it points at a week or a day the plan no longer has. */
function runRows({ facts: { run }, update: { plan } }: PlannedUpdate, at: Instant): IncomingRow[] {
  const { next_week_number: week = null, next_day_id: day = null } = run?.data ?? {};
  if (run === null || week === null || day === null) return [];
  if (week <= weeksIn(plan).length && dayIn(plan, day) !== undefined) return [];
  const pointer = { next_week_number: null, next_day_id: null, next_set_at: null };
  return [liveRow('program_runs', run.id, at, { ...run.data, ...pointer })];
}

/** Puts the new version in the place of the copy (the app's `ProgramUpdateService.apply`). */
async function write(
  deps: ProgramUpdatesDeps,
  trx: UserTransaction,
  userId: string,
  planned: PlannedUpdate,
): Promise<void> {
  const { facts, update, offer } = planned;
  const { program, run, swaps, exercises } = facts;
  const moments = [program, ...swaps, ...exercises, ...(run === null ? [] : [run])];
  const at = writeMoment(deps.now, ...moments.map((row) => row.updatedAt));
  const data = ROW_DATA.programs.parse({
    name: update.plan.name,
    document: documentOf(update.plan),
    original: documentOf(update.original),
  });
  await writeThrough(deps.writer, trx, userId, [
    ...exerciseRows(planned, at),
    liveRow('programs', program.id, at, data as RowData),
    ...runRows(planned, at),
    ...swapRows(planned, at),
  ]);
  await moveFormerIds(deps, trx, userId, {
    brought: planOf(offer.program),
    known: new Map(exercises.map((row) => [row.id, updateExerciseOf(row)])),
    former: deps.formerFor(userId),
    slots: { programId: program.id, ids: update.formerSlots },
  });
}

export function createProgramUpdatesService(deps: ProgramUpdatesDeps): ProgramUpdatesService {
  const { scope } = deps;
  return {
    list: (userId) =>
      scope(userId, async (trx) =>
        (await available(deps, trx, userId)).map(({ update }) => update),
      ),
    preview: (userId, programId) => scope(userId, (trx) => planned(deps, trx, userId, programId)),
    apply: (userId, programId, choice) =>
      scope(userId, async (trx) => {
        const plan = await planned(deps, trx, userId, programId, choice);
        if (plan === null) return null;
        if (plan.update.kind === 'losesEdits' && choice.agreed !== 'losesEdits')
          throw new ApiError(
            409,
            'loses_edits',
            "The plan changed in the meantime; updating it now would lose the lifter's changes",
          );
        await write(deps, trx, userId, plan);
        return { program_id: programId, name: plan.update.plan.name };
      }),
  };
}
