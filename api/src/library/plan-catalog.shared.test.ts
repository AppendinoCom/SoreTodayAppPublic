import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/plan-catalog.json' with { type: 'json' };
import { ownershipOf } from '../engine/catalog/owned-offers.js';
import { plansThatFit, type PlanFilter } from '../engine/catalog/plan-filter.js';
import { plansToShow } from '../engine/catalog/plan-offer.js';
import {
  offerOfEntry,
  planCatalogOf,
  planIndexSchema,
  starterOffers,
  starterPlansSchema,
} from './plan-catalog.js';

const catalog = planCatalogOf([
  ...planIndexSchema
    .parse(shared.index)
    .programs.map((entry) => offerOfEntry(entry, { id: entry.id, days: [] })),
  ...starterOffers(starterPlansSchema.parse(shared.templates)),
]);

interface Named {
  id: string;
  origin?: string | undefined;
}

/** The cases the app reads too (`fixtures/plan-catalog.json`). */
describe('the catalogue of ready-made plans', () => {
  it.each(shared.filters)('$name', ({ filter, ids }) => {
    const found = plansThatFit(filter as PlanFilter, catalog.all);
    expect(found.map((offer) => offer.id)).toEqual(ids);
  });

  it.each(shared.owned)('$name', ({ programs, routines, owned }) => {
    const origins = (named: Named[]) => named.flatMap(({ origin }) => origin ?? []);
    const plans = {
      programs: programs.map(({ id, days }) => ({ id, origins: origins(days) })),
      routineOrigins: new Set(origins(routines)),
    };
    const own = catalog.all
      .map((offer) => [offer.id, ownershipOf(offer, plans)] as const)
      .filter(([, { isOwned }]) => isOwned)
      .map(([id, { programId }]) => [id, programId]);
    expect(Object.fromEntries(own)).toEqual(owned);
  });

  it.each(shared.shown.cases)('$name', ({ owned, ids }) => {
    const plan = { name: 'Plan', file: 'plan.json', daysPerWeek: 3, weeks: 8 };
    const { programs } = planIndexSchema.parse({
      programs: shared.shown.plans.map((entry) => ({ ...plan, ...entry })),
    });
    const offers = programs.map((entry) => offerOfEntry(entry, { id: entry.id, days: [] }));
    const shown = plansToShow(offers, ({ id }) => owned.includes(id));
    expect(shown.map(({ id }) => id)).toEqual(ids);
  });
});
