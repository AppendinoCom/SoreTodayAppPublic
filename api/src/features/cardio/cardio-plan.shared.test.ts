import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { MODALITIES, type ModalityId } from '../../engine/cardio/modality.js';
import {
  activityCardio,
  fulfils,
  plannedAs,
  type PlannedActivity,
} from '../../engine/cardio/planned.js';

interface SharedCases {
  catalogue: unknown[];
  picks: { modality: ModalityId; planned: unknown }[];
  starts_as: { activity: PlannedActivity; minutes: number | null; cardio: unknown }[];
  fulfilled_by: { type: string; by: ModalityId[] }[];
}

// The app is the reference: app/test/domain/cardio/cardio_plan_shared_test.dart reads the same file.
const cases = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-plan.json', import.meta.url), 'utf8'),
) as SharedCases;

describe('planned cardio (shared cases with the app)', () => {
  it('knows the same ways to do cardio', () => {
    expect(
      MODALITIES.map((m) => ({
        id: m.id,
        exercise: m.exerciseId,
        distance: m.hasDistance,
        metrics: [...(m.hasStroke ? ['stroke'] : []), ...m.metrics],
        equipment: m.equipment,
      })),
    ).toEqual(cases.catalogue);
  });

  it.each(cases.picks)('plans $modality as its activity', ({ modality, planned }) => {
    expect(plannedAs(modality)).toEqual(planned);
  });

  it.each(cases.starts_as)('starts $activity for $minutes minutes', (c) => {
    expect(activityCardio(c.activity, c.minutes)).toEqual(c.cardio);
  });

  it.each(cases.fulfilled_by)('counts $type as done', ({ type, by }) => {
    const done = MODALITIES.filter(({ id }) => fulfils(type, new Set([id]))).map(({ id }) => id);
    expect(done).toEqual(by);
  });
});
