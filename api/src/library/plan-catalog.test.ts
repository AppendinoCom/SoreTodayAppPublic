import { mkdir, mkdtemp, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';
import { plansToShow } from '../engine/catalog/plan-offer.js';
import { daysPerWeekOf } from '../engine/plan/days-per-week.js';
import { loadPlanCatalog } from './plan-catalog.js';
import { COLLECTIONS, PUBLIC_COLLECTION } from './plan-collections.js';

/** What a public copy of the code may lack. */
const others = COLLECTIONS.filter((folder) => folder !== PUBLIC_COLLECTION);

const folders: string[] = [];
afterEach(async () => {
  for (const folder of folders.splice(0)) await rm(folder, { recursive: true });
});

/** A folder of the app's files with these in it, by path; and what loading it warned about. */
async function loadedFrom(files: Record<string, unknown>) {
  const root = await mkdtemp(join(tmpdir(), 'plan-catalog-'));
  folders.push(root);
  for (const folder of [...COLLECTIONS, 'templates']) await mkdir(join(root, folder));
  for (const [path, content] of Object.entries(files))
    await writeFile(join(root, path), JSON.stringify(content));
  const warnings: string[] = [];
  const catalog = await loadPlanCatalog(root, (message) => warnings.push(message));
  return { ids: catalog.all.map((offer) => offer.id), catalog, warnings };
}

const entry = (id: string) => ({ id, name: id, file: `${id}.json`, daysPerWeek: 3, weeks: 0 });
const program = (id: string) => ({ id, name: id, days: [] });

describe('reading the ready-made plans', () => {
  it('reads the files the app bundles, every one of them', async () => {
    const warnings: string[] = [];
    const catalog = await loadPlanCatalog(undefined, (message) => warnings.push(message));
    // Only the public collection is sure to be there.
    const isOthers = (warning: string) =>
      others.some((folder) => warning.includes(`${folder}/index.json`));
    expect(warnings.filter((warning) => !isOthers(warning))).toEqual([]);
    expect(catalog.all.length).toBeGreaterThan(5);
    for (const { program, weekCount, daysPerWeek, form } of catalog.all) {
      expect(program['days'], String(program['id'])).not.toEqual([]);
      expect(((program['weeks'] ?? []) as unknown[]).length).toBe(weekCount);
      expect(daysPerWeek === null).toBe(form === 'starter_routine');
    }
  });

  it('has a public copy of every plan of the owner, open to everyone', async () => {
    const catalog = await loadPlanCatalog(undefined, () => undefined);
    const owners = catalog.all.filter(({ visibility }) => visibility === 'owner');
    for (const { id, publicCopy } of owners)
      expect(catalog.get(publicCopy ?? '')?.visibility, id).toBe('everyone');
    const shown = plansToShow(catalog.all, () => false);
    expect(shown).toEqual(catalog.all.filter(({ visibility }) => visibility === 'everyone'));
  });

  it('counts the days a week of a program as the app does', async () => {
    const catalog = await loadPlanCatalog(undefined, () => undefined);
    const programs = catalog.all.filter(({ form }) => form === 'program');
    expect(programs.length).toBeGreaterThan(0);
    for (const { id, program, daysPerWeek } of programs)
      expect({ id, days: daysPerWeekOf(program) }).toEqual({ id, days: daysPerWeek });
  });

  it('starts without a collection, and without any', async () => {
    const some = await loadedFrom({
      'programs/index.json': { programs: [entry('a')] },
      'programs/a.json': program('a'),
    });
    expect(some.ids).toEqual(['a']);
    // The index of every other collection, and the starter plans.
    expect(some.warnings).toHaveLength(others.length + 1);
    const none = await loadedFrom({});
    expect(none.ids).toEqual([]);
  });

  it('leaves out a plan it cannot read, and one listed twice', async () => {
    const { ids, warnings, catalog } = await loadedFrom({
      'programs/index.json': {
        programs: [
          entry('a'),
          entry('gone'),
          entry('broken'),
          { ...entry('a'), file: 'again.json' },
        ],
      },
      'programs/a.json': { ...program('a'), name: 'The first' },
      'programs/again.json': program('a'),
      'programs/broken.json': { id: 'broken' },
      ...Object.fromEntries(others.map((folder) => [`${folder}/index.json`, { programs: [] }])),
      'templates/plans.json': { routines: [], programs: [] },
    });
    expect(ids).toEqual(['a']);
    expect(catalog.get('a')?.program['name']).toBe('The first');
    expect(warnings).toHaveLength(2);
  });

  it("takes a plan that does not say who may get it for its owner's alone", async () => {
    const { catalog } = await loadedFrom({
      'programs/index.json': { programs: [entry('a')] },
      'programs/a.json': program('a'),
    });
    expect(catalog.get('a')?.visibility).toBe('owner');
  });

  it('never reads a file outside its folder', async () => {
    const { ids } = await loadedFrom({
      'programs/index.json': { programs: [{ ...entry('a'), file: '../templates/plans.json' }] },
      'templates/plans.json': {},
    });
    expect(ids).toEqual([]);
  });
});
