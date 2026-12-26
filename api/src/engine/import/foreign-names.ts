import { LibraryMatcher, matchKey } from '../library/exercise-matching.js';
import { FITBOD_NAMES } from './fitbod-names.js';
import type { ForeignFormat } from './foreign-history.js';

/**
 * Names other apps give common lifts, with the library entry each one means
 * (`app/lib/domain/import/foreign_names.dart`). The library writes `Barbell Full Squat` where Hevy
 * and Strong write `Squat (Barbell)`; matching by words alone cannot tell which of thirty squats
 * that is. A name without equipment means the barbell version, as those apps assume.
 */
const ALIASES: Readonly<Record<string, string>> = {
  Squat: 'Barbell Full Squat',
  'Back Squat': 'Barbell Full Squat',
  'Squat (Barbell)': 'Barbell Full Squat',
  'Barbell Squat': 'Barbell Full Squat',
  'Flat Barbell Bench Press': 'Barbell Bench Press',
  'Flat Bench Press': 'Barbell Bench Press',
  'Incline Barbell Bench Press': 'Barbell Incline Bench Press',
  'Lat Pulldown': 'Cable Pulldown',
  'Lat Pulldown (Cable)': 'Cable Pulldown',
  'Lat Pulldown (Machine)': 'Cable Pulldown',
  'Leg Press': 'Sled 45° Leg Press',
  'Leg Press (Machine)': 'Sled 45° Leg Press',
  'Seated Cable Row': 'Cable Seated Row',
  'Seated Row (Cable)': 'Cable Seated Row',
  'Seated Cable Row - V Grip (Cable)': 'Cable Seated Row',
  'Seated Cable Row - Bar Grip': 'Cable Seated Row',
  'Shoulder Press (Dumbbell)': 'Dumbbell Seated Shoulder Press',
  'Seated Shoulder Press (Dumbbell)': 'Dumbbell Seated Shoulder Press',
  'Seated Dumbbell Press': 'Dumbbell Seated Shoulder Press',
  'Dumbbell Curl': 'Dumbbell Biceps Curl',
  'Triceps Pushdown': 'Cable Pushdown',
  'Tricep Pushdown': 'Cable Pushdown',
  'Triceps Pushdown (Cable - Straight Bar)': 'Cable Pushdown',
  'Triceps Rope Pushdown': 'Cable Pushdown (With Rope Attachment)',
  'Rope Pushdown': 'Cable Pushdown (With Rope Attachment)',
  'Skullcrusher (Barbell)': 'Barbell Lying Triceps Extension Skull Crusher',
  'Skull Crusher': 'Barbell Lying Triceps Extension Skull Crusher',
  'Standing Calf Raise': 'Machine Standing Calf Raise',
  'Standing Calf Raise (Machine)': 'Machine Standing Calf Raise',
  'Calf Raise (Machine)': 'Machine Standing Calf Raise',
  'Cable Crossover': 'Cable Standing Fly',
  'Cable Fly': 'Cable Standing Fly',
  'Cable Fly Crossovers': 'Cable Standing Fly',
  'Chest Dip': 'Chest Dip',
  Dips: 'Chest Dip',
  Dip: 'Chest Dip',
  'Triceps Dip': 'Triceps Dip',
  Crunch: 'Crunch Floor',
  Crunches: 'Crunch Floor',
  Running: 'Run',
  Run: 'Run',
  Treadmill: 'Run (Equipment)',
  'Running (Treadmill)': 'Run (Equipment)',
};

/** Remarks in parentheses that do not say which exercise it is. */
const BODYWEIGHT_REMARK = /\s*\((body ?weight)\)/gi;

/** Finds library entries for the names other apps write. */
export class ForeignNameMatcher<E extends { name: string }> {
  private readonly aliased = new Map<string, E>();
  /** What Fitbod's names mean, undefined for one the library does not have. */
  private readonly fitbod: ReadonlyMap<string, E | undefined>;
  private readonly library: LibraryMatcher<E>;

  constructor(entries: readonly E[]) {
    this.library = new LibraryMatcher(entries);
    // Of two entries with one name the library's comes before the app's own cardio.
    const byName = new Map([...entries].reverse().map((entry) => [entry.name, entry]));
    for (const [foreign, name] of Object.entries(ALIASES)) {
      const entry = byName.get(name);
      if (entry) this.aliased.set(matchKey(foreign), entry);
    }
    this.fitbod = new Map(
      Object.entries(FITBOD_NAMES).map(([foreign, name]) => [
        matchKey(foreign),
        name === null ? undefined : byName.get(name),
      ]),
    );
  }

  /**
   * The library entry `name` means in a file of `format`; undefined when there is none or it could
   * mean several.
   */
  match(name: string, format?: ForeignFormat): E | undefined {
    const key = matchKey(name);
    if (format === 'fitbod' && this.fitbod.has(key)) return this.fitbod.get(key);
    const found = this.aliased.get(key) ?? this.library.match(name);
    if (found) return found;
    const plain = name.replace(BODYWEIGHT_REMARK, '');
    return plain === name ? undefined : this.library.match(plain);
  }
}

/** Muscles that the categories of FitNotes and similar apps stand for. */
const CATEGORY_MUSCLES: ReadonlyMap<string, string> = new Map([
  ['chest', 'Chest'],
  ['back', 'Back'],
  ['lats', 'Lats'],
  ['traps', 'Traps'],
  ['shoulders', 'Shoulders'],
  ['delts', 'Shoulders'],
  ['biceps', 'Biceps'],
  ['triceps', 'Triceps'],
  ['arms', 'Biceps'],
  ['forearms', 'Forearms'],
  ['abs', 'Abs'],
  ['core', 'Abs'],
  ['obliques', 'Obliques'],
  ['legs', 'Legs'],
  ['quads', 'Quads'],
  ['quadriceps', 'Quads'],
  ['hamstrings', 'Hamstrings'],
  ['glutes', 'Glutes'],
  ['calves', 'Calves'],
  ['neck', 'Neck'],
  ['cardio', 'Cardio'],
  ['full body', 'Full Body'],
]);

/** The muscle a category like `Chest` names, if this app knows it. */
export const muscleOfCategory = (category: string | null): string | undefined =>
  category === null ? undefined : CATEGORY_MUSCLES.get(category.trim().toLowerCase());

/** Equipment that Hevy and Strong put in parentheses after a name. */
const EQUIPMENT_WORDS: ReadonlyMap<string, string> = new Map([
  ['barbell', 'barbell'],
  ['dumbbell', 'dumbbell'],
  ['kettlebell', 'kettlebell'],
  ['cable', 'cable'],
  ['machine', 'machine'],
  ['smith machine', 'smith-machine'],
  ['band', 'band'],
  ['resistance band', 'band'],
  ['bodyweight', 'bodyweight'],
  ['ez bar', 'ez-bar'],
  ['trap bar', 'trap-bar'],
  ['weighted', 'added-weight'],
]);

/** The equipment the parentheses of a name like `Curl (Dumbbell)` give. */
export function equipmentOfName(name: string): string[] {
  const remark = /\(([^)]*)\)\s*$/.exec(name)?.[1];
  const equipment = EQUIPMENT_WORDS.get(remark?.trim().toLowerCase() ?? '');
  return equipment === undefined ? [] : [equipment];
}
