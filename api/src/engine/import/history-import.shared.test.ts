import { beforeAll, describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/history-import.json' with { type: 'json' };
import { loadExerciseLibrary } from '../../library/exercise-library.js';
import { FITBOD_NAMES } from './fitbod-names.js';
import { ForeignFileError, type ForeignFormat } from './foreign-history.js';
import { ForeignNameMatcher } from './foreign-names.js';
import { FILE_CLOCK, importedCase, type HistoryCase } from './history-import.cases.js';
import { readForeignHistory } from './read-history.js';
import { stableIdOf } from './stable-id.js';

/** The app's cases, run by its tests as well (`history_import_shared_test.dart`). */

let matcher: ForeignNameMatcher<{ id: string; name: string }>;

beforeAll(async () => {
  matcher = new ForeignNameMatcher((await loadExerciseLibrary()).all);
});

describe('the history of another app', () => {
  it('has the ids the app gives it', () => {
    for (const [text, id] of Object.entries(shared.stableIds)) expect(stableIdOf(text)).toBe(id);
  });

  it('names exercises of the library', () => {
    const found = Object.keys(shared.names).map((name) => [name, matcher.match(name)?.id ?? null]);
    expect(Object.fromEntries(found)).toEqual(shared.names);
  });

  it('knows what Fitbod means by its names', () => {
    const found = Object.keys(shared.fitbodNames).map((name) => [
      name,
      matcher.match(name, 'fitbod')?.id ?? null,
    ]);
    expect(Object.fromEntries(found)).toEqual(shared.fitbodNames);
  });

  it('has every name of the Fitbod table in the library', () => {
    const missing = Object.entries(FITBOD_NAMES).filter(
      ([name, entry]) => entry !== null && matcher.match(name, 'fitbod')?.name !== entry,
    );
    expect(missing).toEqual([]);
  });

  it.each(shared.cases)('$name', ({ expected, ...each }) => {
    expect(importedCase(each as unknown as HistoryCase, matcher)).toEqual(expected);
  });

  it.each(shared.refused)('is refused: $name', ({ format, csv, problem, column, looksLike }) => {
    const read = () =>
      readForeignHistory(format as ForeignFormat, csv, { zone: FILE_CLOCK, assumedUnit: 'kg' });
    expect(read).toThrow(ForeignFileError);
    try {
      read();
    } catch (error) {
      const { problem: found, about } = error as ForeignFileError;
      expect([found, about.column ?? null, about.looksLike ?? null]).toEqual([
        problem,
        column,
        looksLike,
      ]);
    }
  });
});
