import type { UserScope } from '../../db/user-scope.js';
import { ownershipOf, type LifterPlans } from '../../engine/catalog/owned-offers.js';
import { plansThatFit, type PlanFilter } from '../../engine/catalog/plan-filter.js';
import { plansToShow, type PlanOffer } from '../../engine/catalog/plan-offer.js';
import {
  exerciseIdsOf,
  planDays,
  planTechniques,
  planWeeks,
  type PlanDay,
  type PlanTechnique,
  type PlanWeek,
} from '../../engine/catalog/plan-week.js';
import { isRecord, type JsonRecord } from '../../engine/plan/program-day.js';
import type { LibraryExercise } from '../../library/exercise-library.js';
import type { PlanCatalog } from '../../library/plan-catalog.js';
import type { SlotDocument } from '../../model/documents.js';
import { ApiError } from '../../plugins/api-error.js';
import { addPlan, type AddPlanDeps, type PlanAdded } from './add-plan.js';
import {
  createProgramUpdatesService,
  type ProgramUpdatesService,
} from './updates/updates.service.js';

/** A ready-made plan as the list shows it. */
export interface CatalogPlanView {
  id: string;
  form: PlanOffer['form'];
  type: PlanOffer['type'];
  name: string;
  summary: string;
  version: string | null;
  weeks: number;
  cycle_days: number | null;
  days_per_week: PlanOffer['daysPerWeek'];
  levels: PlanOffer['levels'];
  audience: PlanOffer['audience'];
  goals: PlanOffer['goals'];
  split: PlanOffer['split'];
  equipment: string[];
  visibility: PlanOffer['visibility'];
  is_owned: boolean;
  owned_program_id: string | null;
}

export interface PlanExerciseView {
  id: string;
  name: string;
  primary_muscles: string[];
  secondary_muscles: string[];
  equipment: string[];
  note: string | null;
  video_url: string | null;
  library_id: string | null;
  substitution_ids: string[];
}

/** One plan with what one of its weeks has. */
export interface CatalogPlanDetail extends CatalogPlanView {
  description: string | null;
  techniques: PlanTechnique[];
  week_list: PlanWeek[];
  week: PlanWeek & { days: (PlanDay & { slots: SlotDocument[] })[] };
  exercises: PlanExerciseView[];
}

export interface PlanCatalogService {
  /** The plans the lifter may have that fit the filter, in the order of the app. */
  list(userId: string, filter: PlanFilter): Promise<CatalogPlanView[]>;
  /** Null for a plan that is not there, or not for this lifter. */
  get(userId: string, id: string, week: number): Promise<CatalogPlanDetail | null>;
  /** Makes the plan, or one routine of a folder, the lifter's own; null as in `get`. */
  add(userId: string, id: string, dayId?: string): Promise<PlanAdded | null>;
  /** Newer versions of the programs the lifter has. */
  updates: ProgramUpdatesService;
}

export interface PlanCatalogDeps extends Omit<AddPlanDeps, 'former'> {
  scope: UserScope;
  catalog: PlanCatalog;
  /** The accounts that see the plans of the owner of this server. */
  ownerUserIds: readonly string[];
  libraryExercise(id: string): LibraryExercise | undefined;
}

function viewOf(offer: PlanOffer, plans: LifterPlans): CatalogPlanView {
  const { id, form, type, name, summary, version, levels, audience, goals, split } = offer;
  const { isOwned, programId } = ownershipOf(offer, plans);
  return {
    ...{ id, form, type, name, summary, version, levels, audience, goals, split },
    weeks: offer.weekCount,
    cycle_days: offer.cycleDays,
    days_per_week: offer.daysPerWeek,
    equipment: offer.equipment,
    visibility: offer.visibility,
    is_owned: isOwned,
    owned_program_id: programId,
  };
}

const text = (value: unknown): string | null => (typeof value === 'string' ? value : null);
const texts = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((each) => typeof each === 'string') : [];
const records = (value: unknown): JsonRecord[] =>
  Array.isArray(value) ? value.filter(isRecord) : [];

/** An exercise as the plan brings it. */
const broughtExercise = (id: string, own: JsonRecord): PlanExerciseView => ({
  id,
  name: text(own['name']) ?? id,
  primary_muscles: texts(own['muscles']),
  secondary_muscles: texts(own['secondaryMuscles']),
  equipment: texts(own['equipment']),
  note: text(own['note']),
  video_url: text(own['video']),
  library_id: text(own['libraryId']),
  substitution_ids: texts(own['subs']),
});

/** One of the library: a starter plan brings no exercises of its own. */
const libraryView = (id: string, library: LibraryExercise | undefined): PlanExerciseView => ({
  id,
  name: library?.name ?? id,
  primary_muscles: library?.primaryMuscles ?? [],
  secondary_muscles: library?.secondaryMuscles ?? [],
  equipment: library?.equipment ?? [],
  note: null,
  video_url: null,
  library_id: library?.libraryId ?? null,
  substitution_ids: [],
});

function detailOf(
  { program }: PlanOffer,
  view: CatalogPlanView,
  weekNumber: number,
  libraryExercise: PlanCatalogDeps['libraryExercise'],
): CatalogPlanDetail {
  const weekList = planWeeks(program);
  const week = weekList[weekNumber - 1];
  if (week === undefined) throw new ApiError(404, 'not_found', 'The plan has no such week');
  const days = planDays(program, weekNumber);
  const own = new Map(records(program['exercises']).map((each) => [String(each['id']), each]));
  const ids = exerciseIdsOf(days, (id) => texts(own.get(id)?.['subs']));
  return {
    ...view,
    description: text(program['description']),
    techniques: planTechniques(program),
    week_list: weekList,
    // The app's own files, so their slots are slots.
    week: { ...week, days: days as CatalogPlanDetail['week']['days'] },
    exercises: ids.map((id) => {
      const brought = own.get(id);
      return brought ? broughtExercise(id, brought) : libraryView(id, libraryExercise(id));
    }),
  };
}

export function createPlanCatalogService(deps: PlanCatalogDeps): PlanCatalogService {
  const { scope, catalog, repository } = deps;
  const owners = new Set(deps.ownerUserIds);
  const isFor = (userId: string) => (offer: PlanOffer) =>
    offer.visibility === 'everyone' || owners.has(userId);
  const formerFor = (userId: string) => catalog.former[owners.has(userId) ? 'owner' : 'everyone'];
  const find = (userId: string, id: string): PlanOffer | null => {
    const offer = catalog.get(id);
    return offer !== undefined && isFor(userId)(offer) ? offer : null;
  };
  return {
    list: (userId, filter) =>
      scope(userId, async (trx) => {
        const plans = await repository.plans(trx);
        const isOwned = (offer: PlanOffer) => ownershipOf(offer, plans).isOwned;
        const offers = plansToShow(catalog.all.filter(isFor(userId)), isOwned);
        return plansThatFit(filter, offers).map((offer) => viewOf(offer, plans));
      }),
    get: async (userId, id, week) => {
      const offer = find(userId, id);
      if (offer === null) return null;
      const plans = await scope(userId, (trx) => repository.plans(trx));
      return detailOf(offer, viewOf(offer, plans), week, deps.libraryExercise);
    },
    add: async (userId, id, dayId) => {
      const offer = find(userId, id);
      const adding = { ...deps, former: formerFor(userId) };
      return offer && scope(userId, (trx) => addPlan(adding, trx, userId, offer, dayId));
    },
    updates: createProgramUpdatesService({ ...deps, isFor, formerFor }),
  };
}
