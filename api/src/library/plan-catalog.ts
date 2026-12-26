import { readFile } from 'node:fs/promises';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { z } from 'zod';
import {
  inListOrder,
  PLAN_AUDIENCES,
  PLAN_GOALS,
  PLAN_LEVELS,
  PLAN_SPLITS,
  PLAN_TYPES,
  PLAN_VISIBILITIES,
  type PlanOffer,
} from '../engine/catalog/plan-offer.js';
import { starterProgram, starterRoutineProgram } from '../engine/catalog/starter-plans.js';
import {
  formerExercisesOf,
  NO_FORMER_EXERCISES,
  type FormerExercises,
} from '../engine/plan-update/former-exercises.js';
import type { JsonRecord } from '../engine/plan/program-day.js';
import { COLLECTIONS, PUBLIC_COLLECTION } from './plan-collections.js';

/**
 * The ready-made plans the app bundles (docs/PROGRAM_CATALOG.md): the programs and folders of
 * routines of `COLLECTIONS`, and the starter plans of `templates/plans.json`.
 * They are the app's own files, read once at start; the server keeps no copy.
 */

/** The folder of the app's files that the paths below are in. */
export const DEFAULT_CATALOG_PATH = resolve(
  dirname(fileURLToPath(import.meta.url)),
  '../../../app/assets',
);

/** What earlier versions of a collection's programs said and no longer do. */
const FORMER_EXERCISES = 'former_exercises.json';
const STARTER_PLANS = 'templates/plans.json';
const LANGUAGE = 'en';

export interface PlanCatalog {
  /** Every plan, in the order the app lists them. */
  all: readonly PlanOffer[];
  get(id: string): PlanOffer | undefined;
  /** What earlier versions of the plans said about their exercises, for whom it is about. */
  former: Record<PlanOffer['visibility'], FormerExercises>;
}

const levels = z.array(z.enum(PLAN_LEVELS)).default([]);
const document = z.looseObject({ id: z.string(), name: z.string(), days: z.array(z.unknown()) });

/** What an entry leaves out about who may get it makes it its owner's alone, as in the app. */
const entrySchema = z.object({
  id: z.string(),
  name: z.string(),
  file: z.string().regex(/^[\w.-]+\.json$/),
  summary: z.string().default(''),
  version: z.string().nullable().default(null),
  daysPerWeek: z.number().int(),
  daysPerWeekMost: z.number().int().optional(),
  weeks: z.number().int(),
  cycleDays: z.number().int().nullable().default(null),
  formerIds: z.array(z.string()).default([]),
  publicCopy: z.string().nullable().default(null),
  type: z.enum(PLAN_TYPES).default('program'),
  levels,
  audience: z.enum(PLAN_AUDIENCES).default('all'),
  goals: z.array(z.enum(PLAN_GOALS)).default([]),
  split: z.array(z.enum(PLAN_SPLITS)).default([]),
  equipment: z.array(z.string()).default([]),
  visibility: z.enum(PLAN_VISIBILITIES).default('owner'),
});
type IndexEntry = z.output<typeof entrySchema>;

export const planIndexSchema = z.object({ programs: z.array(entrySchema).default([]) });

const localText = z.record(z.string(), z.string()).transform((text) => text[LANGUAGE] ?? '');
const slots = z.array(z.record(z.string(), z.unknown())).default([]);
export const starterPlansSchema = z.object({
  routines: z
    .array(z.object({ id: z.string(), name: localText, summary: localText, slots, levels }))
    .default([]),
  programs: z
    .array(
      z.object({
        id: z.string(),
        name: localText,
        summary: localText,
        levels,
        days: z.array(
          z.object({ routine: z.string().optional(), name: localText.optional(), slots }),
        ),
        weeks: z.array(z.object({ rir: z.number() })).default([]),
      }),
    )
    .default([]),
});

export function offerOfEntry(entry: IndexEntry, program: JsonRecord): PlanOffer {
  const { id, name, summary, version, cycleDays, formerIds, publicCopy, type } = entry;
  return {
    ...{ id, name, summary, version, cycleDays, formerIds, publicCopy, type, program },
    form: type === 'routines' ? 'folder' : 'program',
    weekCount: entry.weeks,
    daysPerWeek: { fewest: entry.daysPerWeek, most: entry.daysPerWeekMost ?? entry.daysPerWeek },
    levels: entry.levels,
    audience: entry.audience,
    goals: entry.goals,
    split: entry.split,
    equipment: entry.equipment,
    visibility: entry.visibility,
  };
}

/** The starter plans; they are nobody's in particular, so everyone may have them. */
export function starterOffers(file: z.output<typeof starterPlansSchema>): PlanOffer[] {
  const common = {
    version: null,
    cycleDays: null,
    audience: 'all',
    goals: [],
    split: [],
    equipment: [],
    visibility: 'everyone',
    formerIds: [],
    publicCopy: null,
  } satisfies Partial<PlanOffer>;
  return [
    ...file.programs.map((plan): PlanOffer => ({
      ...{ ...common, id: plan.id, name: plan.name, summary: plan.summary, levels: plan.levels },
      form: 'starter_program',
      type: 'program',
      weekCount: plan.weeks.length,
      daysPerWeek: { fewest: plan.days.length, most: plan.days.length },
      program: starterProgram(
        { ...plan, weekRirs: plan.weeks.map((week) => week.rir) },
        file.routines,
      ),
    })),
    ...file.routines.map((plan): PlanOffer => ({
      ...{ ...common, id: plan.id, name: plan.name, summary: plan.summary, levels: plan.levels },
      form: 'starter_routine',
      type: 'routines',
      weekCount: 0,
      daysPerWeek: null,
      program: starterRoutineProgram(plan, plan.summary),
    })),
  ];
}

/** The catalogue of these plans; an id two of them have is the first one's. */
export function planCatalogOf(
  offers: readonly PlanOffer[],
  former: PlanCatalog['former'] = { everyone: NO_FORMER_EXERCISES, owner: NO_FORMER_EXERCISES },
): PlanCatalog {
  const byId = new Map<string, PlanOffer>();
  for (const offer of offers) if (!byId.has(offer.id)) byId.set(offer.id, offer);
  return { all: inListOrder([...byId.values()]), get: (id) => byId.get(id), former };
}

export const EMPTY_PLAN_CATALOG: PlanCatalog = planCatalogOf([]);

type Warn = (message: string) => void;

/** What `read` gives, or `otherwise` and a warning: a missing file is no reason not to start. */
async function orWarn<T>(warn: Warn, path: string, otherwise: T, read: () => Promise<T>) {
  try {
    return await read();
  } catch (error) {
    warn(`Ready-made plans not loaded from ${path}: ${String(error)}`);
    return otherwise;
  }
}

const readJson = async (path: string): Promise<unknown> =>
  JSON.parse(await readFile(path, 'utf8')) as unknown;

async function collectionOffers(folder: string, warn: Warn): Promise<PlanOffer[]> {
  const indexPath = join(folder, 'index.json');
  const index = await orWarn(warn, indexPath, { programs: [] }, async () =>
    planIndexSchema.parse(await readJson(indexPath)),
  );
  const offers: PlanOffer[] = [];
  for (const entry of index.programs) {
    const path = join(folder, entry.file);
    const program = await orWarn<JsonRecord | null>(warn, path, null, async () =>
      document.parse(await readJson(path)),
    );
    if (program !== null) offers.push(offerOfEntry(entry, program));
  }
  return offers;
}

/** A collection whose programs never changed has no such file. */
async function formerOf(folder: string): Promise<JsonRecord> {
  try {
    return z.record(z.string(), z.unknown()).parse(await readJson(join(folder, FORMER_EXERCISES)));
  } catch (error) {
    if (error instanceof Error && 'code' in error && error.code === 'ENOENT') return {};
    throw error;
  }
}

/** Reads the catalogue from the folder of the app's files; what is missing there is left out. */
export async function loadPlanCatalog(
  path: string = DEFAULT_CATALOG_PATH,
  warn: Warn = () => undefined,
): Promise<PlanCatalog> {
  const offers: PlanOffer[] = [];
  const former = new Map<string, JsonRecord>();
  for (const collection of COLLECTIONS) {
    offers.push(...(await collectionOffers(join(path, collection), warn)));
    former.set(collection, await formerOf(join(path, collection)));
  }
  const starters = join(path, STARTER_PLANS);
  offers.push(
    ...(await orWarn<PlanOffer[]>(warn, starters, [], async () =>
      starterOffers(starterPlansSchema.parse(await readJson(starters))),
    )),
  );
  return planCatalogOf(offers, {
    everyone: formerExercisesOf([former.get(PUBLIC_COLLECTION)!]),
    owner: formerExercisesOf([...former.values()]),
  });
}
