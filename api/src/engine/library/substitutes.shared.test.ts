import { beforeAll, describe, expect, it } from 'vitest';
import fixture from '../../../../fixtures/substitutes.json' with { type: 'json' };
import { loadExerciseLibrary } from '../../library/exercise-library.js';
import { missingEquipment } from './equipment-needs.js';
import { gymItemsOf } from './gym-items.js';
import { rankSubstitutes, type Candidate } from './substitutes.js';

/** The cases the app's swap is held to as well (`app/test/domain/gym/substitutes_shared_test.dart`). */

interface SharedCase {
  of: string;
  at: string;
  missing?: string[];
  best: string[];
}

const shared = fixture as {
  gyms: Record<string, string[] | null>;
  trained: string[];
  own: (Record<string, unknown> & { id: string; name: string; source: string })[];
  cases: SharedCase[];
};

const strings = (value: unknown) => (value ?? []) as string[];
const catalogue: Candidate[] = [];

beforeAll(async () => {
  const library = await loadExerciseLibrary();
  catalogue.push(
    ...library.all.map((entry) => ({
      ...{ id: entry.id, name: entry.name, equipment: entry.equipment, source: 'library' },
      ...{ primary_muscles: entry.primaryMuscles, input_mode: entry.inputMode },
      ...{ is_archived: false, library_id: entry.libraryId },
    })),
    ...shared.own.map((e) => ({
      ...{ id: e.id, name: e.name, equipment: strings(e['equipment']), source: e.source },
      ...{ primary_muscles: strings(e['muscles']), input_mode: null },
      is_archived: e['archived'] === true,
      library_id: (e['libraryId'] as string | undefined) ?? null,
    })),
  );
});

describe('what stands in for an exercise', () => {
  it.each(shared.cases.map((each) => [`${each.of} at ${each.at}`, each] as const))(
    '%s',
    (_name, { of, at, missing, best }) => {
      const original = catalogue.find((exercise) => exercise.id === of)!;
      const items = shared.gyms[at] ?? null;
      const gym = items === null ? null : gymItemsOf(items);
      if (gym !== null) expect(missingEquipment(original, gym)).toEqual(missing);
      const options = { gym, trained: new Set(shared.trained), except: new Set<string>() };
      const ranked = rankSubstitutes(original, catalogue, { ...options, limit: 6 });
      expect(ranked.map((exercise) => exercise.id)).toEqual(best);
    },
  );
});
