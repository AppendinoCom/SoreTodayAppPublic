import type { TimeZone } from '../calendar/time-zone.js';
import { convertHistory, type ImportedSet } from './convert-history.js';
import type { ForeignNameMatcher } from './foreign-names.js';
import { withoutWalks, type ForeignFormat, type ForeignWeightUnit } from './foreign-history.js';
import { readForeignHistory } from './read-history.js';
import type { KnownExercise } from './resolve-names.js';

/** One case of `fixtures/history-import.json`, which the app's tests run as well. */
export interface HistoryCase {
  format: ForeignFormat;
  unit?: ForeignWeightUnit;
  csv: string;
  existing?: { id: string; name: string; source: KnownExercise['source']; archived?: boolean }[];
  picked?: Record<string, string>;
  includeWalks?: boolean;
}

/** A clock that is UTC itself, so a moment reads as the file writes it. */
export const FILE_CLOCK: Pick<TimeZone, 'momentOf'> = { momentOf: (wall) => Date.UTC(...wall) };

const clock = (moment: number): string => new Date(moment).toISOString().slice(0, 19);

/** What is set, by the names the fixture has. */
const setOf = (set: ImportedSet): Record<string, unknown> =>
  Object.fromEntries(Object.entries(set).filter(([, value]) => value !== null));

/** What taking a case in brings, in the shape the fixture keeps it. */
export function importedCase(
  { format, unit = 'kg', csv, existing = [], picked = {}, includeWalks = false }: HistoryCase,
  matcher: ForeignNameMatcher<{ id: string; name: string }>,
) {
  const read = readForeignHistory(format, csv, { zone: FILE_CLOCK, assumedUnit: unit });
  const history = includeWalks ? read : withoutWalks(read);
  const { names, workouts, notes } = convertHistory(history, {
    matcher,
    existing: existing.map(({ archived = false, ...rest }) => ({ ...rest, isArchived: archived })),
    picked: new Map(Object.entries(picked)),
  });
  return {
    unit: history.weightUnit,
    isUnitStated: history.isUnitStated,
    skippedRows: history.skippedRows,
    ...(history.walks && { walks: history.walks.length }),
    names: Object.fromEntries(
      [...names.byName.values()].map(({ name, exerciseId, origin, setCount }) => [
        name,
        [exerciseId, origin, setCount],
      ]),
    ),
    newExercises: names.newExercises,
    workouts: workouts.map(({ id, startedAt, completedAt, name, plan, exercises }) => ({
      ...{ id, startedAt: clock(startedAt), completedAt: clock(completedAt), name, plan },
      exercises: exercises.map(({ exerciseId, slotId, sets }) => ({
        ...{ exercise: exerciseId, slot: slotId, sets: sets.map(setOf) },
      })),
    })),
    notes: notes.map(({ exerciseId, text, createdAt }) => ({
      ...{ exercise: exerciseId, text, at: clock(createdAt) },
    })),
  };
}
