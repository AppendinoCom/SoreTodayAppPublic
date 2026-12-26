import type { CsvTable } from './csv-table.js';
import {
  EMPTY_SET,
  exerciseIn,
  isEmptySet,
  WorkoutCollector,
  type ForeignCardio,
  type ForeignHistory,
  type ForeignSet,
} from './foreign-history.js';
import {
  countOf,
  kilogramsOf,
  metersOf,
  numberOf,
  secondsOf,
  textOf,
  type MomentReader,
} from './foreign-values.js';
import type { Cell } from './hevy-strong.js';

/** The numbers above zero, which Fitbod writes where there is none. */
function cardioOf(amounts: Record<'incline' | 'level' | 'pool' | 'laps', number | null>) {
  const known = Object.entries(amounts).filter(([, value]) => value !== null && value > 0);
  return known.length === 0 ? null : (Object.fromEntries(known) as ForeignCardio);
}

function fitbodSet(name: string, cell: Cell): ForeignSet {
  const reps = countOf(cell('Reps'));
  const meters = metersOf(cell('Distance(m)'), 'm');
  // A swim has the lengths swum as its reps and the pool's as its distance.
  const swum = name === 'Swimming' && reps !== null && meters !== null;
  return {
    ...EMPTY_SET,
    kind: cell('isWarmup').toLowerCase() === 'true' ? 'warmup' : 'working',
    weightKg: kilogramsOf(cell('Weight(kg)'), 'kg'),
    reps: swum ? null : reps,
    seconds: secondsOf(cell('Duration(s)')),
    meters: swum ? Math.round(meters * reps * 10) / 10 : meters,
    cardio: cardioOf({
      incline: numberOf(cell('Incline')),
      level: numberOf(cell('Resistance')),
      pool: swum ? Math.round(meters) : null,
      laps: swum ? reps : null,
    }),
  };
}

/**
 * Fitbod's "Export Workout Data" file, one row per set: `Date, Exercise, Reps, Weight(kg),
 * Duration(s), Distance(m), Incline, Resistance, isWarmup, Note, multiplier`. `Date` is when the
 * workout began, in UTC and the same on all its rows. Weights are in kilograms whatever the
 * lifter's unit, a dumbbell's is that of one; `multiplier` is what Fitbod counts the volume by and
 * is not needed. Notes are written without quotes. The file has no name, end or effort of a
 * workout. Every walk of Apple Health is a workout of its own; those are the history's `walks`.
 */
export function readFitbod(table: CsvTable, moments: MomentReader): ForeignHistory {
  const collector = new WorkoutCollector();
  for (const row of table.rows) {
    const cell: Cell = (name) => table.cell(row, name);
    const date = cell('Date');
    const startedAt = moments.read(date);
    const name = textOf(cell('Exercise'));
    const set = name === null ? EMPTY_SET : fitbodSet(name, cell);
    if (startedAt === null || name === null || isEmptySet(set)) {
      collector.skippedRows += 1;
      continue;
    }
    const workout = collector.workout(date, () => ({
      ...{ key: `fitbod|${date}`, sourceId: null, startedAt },
      ...{ title: null, endedAt: null, note: null, exercises: [] },
    }));
    exerciseIn(workout, name).sets.push({ ...set, note: textOf(table.unquotedCell(row, 'Note')) });
  }
  const { workouts, skippedRows } = collector;
  return {
    ...{ format: 'fitbod', workouts, weightUnit: 'kg', isUnitStated: true, skippedRows },
    walks: workouts.filter(({ exercises }) => exercises.every(({ name }) => name === 'Walking')),
  };
}
