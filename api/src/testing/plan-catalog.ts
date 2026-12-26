import shared from '../../../fixtures/plan-catalog-copy.json' with { type: 'json' };
import type { PlanOffer } from '../engine/catalog/plan-offer.js';
import type { JsonRecord } from '../engine/plan/program-day.js';
import {
  offerOfEntry,
  planCatalogOf,
  starterOffers,
  starterPlansSchema,
  type PlanCatalog,
} from '../library/plan-catalog.js';

type Entry = Parameters<typeof offerOfEntry>[0];

const offer = (program: JsonRecord, over: Partial<Entry>): PlanOffer =>
  offerOfEntry(
    {
      ...{ id: String(program['id']), name: String(program['name']), file: 'p.json', summary: '' },
      ...{ version: null, daysPerWeek: 4, weeks: 0, cycleDays: null, formerIds: [] },
      ...{
        publicCopy: null,
        type: 'program',
        levels: ['intermediate'],
        audience: 'all',
        goals: [],
        split: [],
      },
      ...{ equipment: [], visibility: 'everyone' },
      ...over,
    },
    program,
  );

/**
 * A small catalogue out of the shared cases: the program `waves` (once `old-waves`), the folder
 * `folder-2`, the starter plans `starter-2` and `push` for everyone, and the program `secret`, of
 * which `waves` is the public copy, and the folder `secret-folder` for the owner's accounts only.
 */
export function testPlanCatalog(): PlanCatalog {
  const folder = shared.folderSource as unknown as JsonRecord;
  const program = shared.programSource as unknown as JsonRecord;
  const routines = { type: 'routines', daysPerWeek: 2 } as const;
  return planCatalogOf([
    offer(program, { weeks: 3, daysPerWeek: 1, formerIds: ['old-waves'] }),
    offer(
      { ...program, id: 'secret', name: 'Secret' },
      { visibility: 'owner', weeks: 3, publicCopy: 'waves' },
    ),
    offer(folder, routines),
    offer({ ...folder, id: 'secret-folder' }, { ...routines, visibility: 'owner' }),
    ...starterOffers(starterPlansSchema.parse(shared.templates)),
  ]);
}
