import { ApiProblem } from '../../api/client';
import type { HistoryFormat, HistoryPreview, ImportedName } from '../../api/types';
import { formatNumber, parseDay } from '../../lib/format';
import { locale, t } from '../../text/text';

/** An app a history comes from, with how it exports it. */
interface AppFile<F extends string> {
  format: F;
  name: string;
  how: string;
}
/** An app whose export is a table of sets. */
export type CsvApp = AppFile<HistoryFormat>;
/** The first SoreToday, whose export also holds a program, its swaps and the settings. */
export type OldApp = AppFile<'oldApp'>;
export type SourceApp = CsvApp | OldApp;

const CSV_APPS: readonly CsvApp[] = [
  {
    format: 'hevy',
    name: 'Hevy',
    how: t(
      'In Hevy, go to Profile → Settings → Export & Import Data → Export Workouts, and send the CSV file to this device.',
    ),
  },
  {
    format: 'strong',
    name: 'Strong',
    how: t(
      'In Strong, go to Profile → Settings → Export Strong Data, and send the CSV file to this device.',
    ),
  },
  {
    format: 'fitnotes',
    name: 'FitNotes',
    how: t(
      'In FitNotes, go to Settings → Spreadsheet Export, export your workouts as CSV and send the file to this device.',
    ),
  },
  {
    format: 'fitbod',
    name: 'Fitbod',
    how: t(
      'In Fitbod, go to Settings → Export Workout Data, and send the CSV file to this device.',
    ),
  },
  {
    format: 'soretoday',
    name: 'Sore Today',
    how: t(
      'The workouts.csv exported from Sore Today, here or in the phone app. Unzip the export first if it came as a .zip.',
    ),
  },
];

export const OLD_APP: OldApp = {
  format: 'oldApp',
  name: t('SoreToday (old app)'),
  how: t(
    'In the old SoreToday app, go to Settings → Export progress and send the file to this device. It brings your program, log, notes and settings.',
  ),
};

/** In the app's order: the first SoreToday comes before this app's own table. */
export const SOURCE_APPS: readonly SourceApp[] = [
  ...CSV_APPS.slice(0, -1),
  OLD_APP,
  ...CSV_APPS.slice(-1),
];

export const appOf = (format: HistoryFormat): CsvApp =>
  CSV_APPS.find((app) => app.format === format) ?? CSV_APPS[0]!;

/** The longest file the server takes, in bytes (`MAX_FILE_CHARS` of the API). */
export const MAX_FILE_BYTES = 18_000_000;

/** An exercise the lifter chose for a name of the file. */
export interface Pick {
  id: string;
  name: string;
}
export type Picks = ReadonlyMap<string, Pick>;

/** A name of the file with what it becomes once the lifter's choices count. */
export interface NameRow extends ImportedName {
  pick: Pick | null;
}

/** The names nothing was found for first, then those found, each A to Z. */
export function nameRows(names: readonly ImportedName[], picks: Picks) {
  const rows = names.map((name): NameRow => ({ ...name, pick: picks.get(name.name) ?? null }));
  return {
    missing: rows.filter(({ origin }) => origin === 'created'),
    found: rows.filter(({ origin }) => origin !== 'created'),
  };
}

/** How many exercises the names come to: known ones, and new ones the import makes. */
export function exerciseCounts(names: readonly ImportedName[], picks: Picks) {
  const known = new Set<string>();
  const created = new Set<string>();
  for (const { name, exercise_id, origin } of names) {
    const pick = picks.get(name);
    if (pick) known.add(pick.id);
    else (origin === 'created' ? created : known).add(exercise_id);
  }
  return { known: known.size, created: created.size };
}

const dayFormat = new Intl.DateTimeFormat(locale(), {
  ...({ month: 'short', day: 'numeric', year: 'numeric' } as const),
});

/** The first and last day of the file: `Mar 7, 2024 – Dec 18, 2026`. */
export function datesText({
  first_day: first,
  last_day: last,
}: Record<'first_day' | 'last_day', string | null>): string | null {
  if (first === null || last === null) return null;
  const from = dayFormat.format(parseDay(first));
  return first === last ? from : `${from} – ${dayFormat.format(parseDay(last))}`;
}

/** What becomes of workouts that are here already; null when there are none. */
export function knownText({
  new_workouts: added,
  known_workouts: known,
}: Record<'new_workouts' | 'known_workouts', number>) {
  if (known === 0) return null;
  return added === 0
    ? t(
        '{known, plural, one{All is here from an earlier import and will be updated, not added twice.} other{All are here from an earlier import and will be updated, not added twice.}}',
        { known },
      )
    : t(
        '{added, plural, other{{added} new.}} {known, plural, one{{known} is here from an earlier import and will be updated, not added twice.} other{{known} are here from an earlier import and will be updated, not added twice.}}',
        { added, known },
      );
}

/** Workouts of this app's own export that never left the log; null when there are none. */
export const ownText = ({ own_workouts: own }: HistoryPreview): string | null =>
  own === 0
    ? null
    : t(
        '{own, plural, one{{own} workout of this file is still in your log and stays as it is.} other{{own} workouts of this file are still in your log and stay as they are.}}',
        { own },
      );

export const skippedText = (rows: number): string | null =>
  rows === 0
    ? null
    : t(
        '{rows, plural, one{{rows} row has no date, no exercise or nothing measured and stays out.} other{{rows} rows have no date, no exercise or nothing measured and stay out.}}',
        { rows },
      );

/** How many workouts of the file are nothing but a walk. */
export const walksText = (walks: number): string =>
  t(
    '{walks, plural, one{{walks} workout of the file is only a walk.} other{{walks} workouts of the file are only a walk.}}',
    { walks },
  );

/** Why a file was not taken, said so the lifter can act on it. */
export interface Rejection {
  text: string;
  /** The app the file looks to be from: it can be read as that one at once. */
  other: CsvApp | null;
}

export function rejectionOf(app: CsvApp, error: unknown): Rejection {
  const plain = (text: string): Rejection => ({ text, other: null });
  if (!(error instanceof ApiProblem)) {
    return plain(
      t('The file could not be read. Pick the CSV file exported from {app}.', { app: app.name }),
    );
  }
  const { column = '', looks_like: looksLike, max_rows: maxRows = 0 } = error.body;
  switch (error.code) {
    case 'history_empty':
      return plain(
        t('The file is empty. Export your history from {app} again.', { app: app.name }),
      );
    case 'history_no_sets':
      return plain(
        t('No row of this {app} export is a set with a date, an exercise and something measured.', {
          app: app.name,
        }),
      );
    case 'history_missing_column': {
      const other = looksLike === undefined ? null : appOf(looksLike);
      const text = t('This is not a {app} export: the column “{column}” is missing.', {
        app: app.name,
        column,
      });
      return {
        other,
        text: other
          ? t('{text} It looks like an export from {app}.', { text, app: other.name })
          : text,
      };
    }
    case 'history_too_long':
      return plain(
        t(
          'The file has more than {rows} rows. Split it between two workouts and import the parts one after another.',
          { rows: formatNumber(maxRows, 0) },
        ),
      );
    case 'history_unreadable':
      return plain(
        t('The file holds something Sore Today cannot keep. Export it from {app} again.', {
          app: app.name,
        }),
      );
    default:
      return plain(error.message);
  }
}

export const tooLargeText = t(
  'The file is larger than {size} MB. Split it between two workouts and import the parts one after another.',
  { size: MAX_FILE_BYTES / 1_000_000 },
);
