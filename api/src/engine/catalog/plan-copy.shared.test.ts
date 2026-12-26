import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/plan-catalog-copy.json' with { type: 'json' };
import { starterOffers, starterPlansSchema } from '../../library/plan-catalog.js';
import type { JsonRecord } from '../plan/program-day.js';
import { copyOfFolderRoutine, copyOfRoutineFolder, exercisesOfRoutine } from './folder-copy.js';
import { withPinnedDefaults, type KnownExercise } from './pinned-defaults.js';
import { ownStarterProgram, ownStarterRoutine } from './starter-plans.js';

const { folderSource, programSource } = shared as unknown as Record<string, JsonRecord>;

/** Ids n1, n2, … in the order they are asked for. */
function numbered(): () => string {
  let count = 0;
  return () => `n${++count}`;
}

/** The cases the app reads too (`fixtures/plan-catalog-copy.json`). */
describe('what adding a ready-made plan writes', () => {
  it.each(shared.folders)('$name', ({ taken, folder, routines }) => {
    const copy = copyOfRoutineFolder(folderSource!, taken, numbered());
    expect(copy).toEqual({ folder, routines });
  });

  it.each(shared.routines)('$name', ({ day, taken, routine, exercises }) => {
    const copy = copyOfFolderRoutine(folderSource!, day, taken, numbered())!;
    expect(copy).toEqual(routine);
    const written = exercisesOfRoutine(copy, folderSource!);
    expect(written.map((exercise) => exercise['id'])).toEqual(exercises);
  });

  it('a day the folder does not have is no routine', () => {
    expect(copyOfFolderRoutine(folderSource!, 'd9', [], numbered())).toBeNull();
  });

  it.each(shared.programs)('$name', ({ known, program }) => {
    const own = new Map(known.map((each): [string, KnownExercise] => [each.id, each]));
    const { exercises } = programSource!;
    expect(withPinnedDefaults(programSource!, own)).toEqual({ ...program, exercises });
  });

  it.each(shared.starters)('$name', ({ id, program, routine }) => {
    const offers = starterOffers(starterPlansSchema.parse(shared.templates));
    const source = offers.find((offer) => offer.id === id)!.program;
    if (program !== undefined) expect(ownStarterProgram(source, numbered())).toEqual(program);
    if (routine !== undefined) expect(ownStarterRoutine(source, numbered())).toEqual(routine);
  });
});
