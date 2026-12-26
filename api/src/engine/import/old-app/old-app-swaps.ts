import type { BackupSlotChange, JsonObject } from '../../backup/backup-format.js';
import { alternativeName, alternativesOf } from '../../plan-file/legacy/catalog.js';
import { entries, isEntry, text, whole, type Entry } from '../../plan-file/legacy/read.js';
import { plannedSets } from '../../plan-file/legacy/sets.js';
import { programDays, records } from '../../plan/program-day.js';
import { weekNumberOf, type OldAppIndex } from './old-app-index.js';
import { textOf, type ReadMoment } from './old-app-moment.js';

const videoOf = (entry: Entry): unknown => entry['youtube url'] ?? entry['youtube_url'];

const firstText = (...candidates: unknown[]): string | undefined =>
  candidates.find((value): value is string => typeof value === 'string' && value.trim() !== '');

/** The slots that hold the exercise, each with its day. */
function slotsOf({ program, exercises }: OldAppIndex, name: string) {
  const id = exercises.find((exercise) => exercise.name === name)?.id;
  if (id === undefined) return [];
  return programDays(program).flatMap((day) =>
    records(day['slots'])
      .filter((slot) => slot['exercise'] === id)
      .map((slot) => ({ slot: String(slot['id']), day: String(day['id']) })),
  );
}

/** One swap was kept as a bare name or an object, several as `changes`. */
function changesOf(data: unknown): Entry[] {
  if (typeof data === 'string') return [{ alternative: { name: data } }];
  if (!isEntry(data)) return [];
  if (Array.isArray(data['changes'])) return entries(data['changes']);
  return 'alternative' in data ? [data] : [];
}

function techniqueId(name: string, index: OldAppIndex, warnings: string[]): string | null {
  const technique = records(index.program['techniques']).find((each) => each['name'] === name);
  if (technique !== undefined) return String(technique['id']);
  warnings.push(`Technique "${name}" of a custom exercise is not in the program`);
  return null;
}

const SET_FIELDS = ['warm-up-sets', 'working-sets', 'last-intensity-sets'];

/**
 * A custom exercise takes the place of the slot's own and, where it names them, of its sets,
 * technique, rest note and input mode.
 */
function customPatch(swap: Entry, custom: Entry, index: OldAppIndex, warnings: string[]): Entry {
  const name = firstText(swap['name'], custom['exercise name']) ?? 'Custom';
  const exercise = index.exerciseIdOf(name, {
    muscleGroup: custom['muscle_group'],
    video: custom['youtube url'],
    note: firstText(custom['notes'], swap['notes']),
    subs: alternativesOf(custom).map((each) =>
      index.exerciseIdOf(alternativeName(each), { video: videoOf(each) }),
    ),
  });
  const planned = plannedSets(custom);
  const technique = text(custom['last-intensity-technique']);
  const input = text(custom['sets_input_mode']);
  return {
    ...{ exercise, note: null },
    ...(SET_FIELDS.some((field) => field in custom) && {
      warmups: planned['warmups'] ?? null,
      sets: planned['sets'] ?? null,
      extensions: planned['extensions'] ?? null,
    }),
    ...('last-intensity-technique' in custom && {
      technique: technique === undefined ? null : techniqueId(technique, index, warnings),
    }),
    ...('rest' in custom && { restNote: text(custom['rest']) ?? null }),
    ...('sets_input_mode' in custom && { input: input === 'numeric' ? null : (input ?? null) }),
  };
}

/** The slot patch of a swap; null for "back to the program's exercise". */
function patchOf(alternative: unknown, index: OldAppIndex, warnings: string[]): Entry | null {
  if (typeof alternative === 'string')
    return { exercise: index.exerciseIdOf(alternative), note: null };
  if (!isEntry(alternative)) return null;
  const custom = alternative['customExercise'] ?? alternative['exercise'];
  if (isEntry(custom)) return customPatch(alternative, custom, index, warnings);
  const exercise = index.exerciseIdOf(alternativeName(alternative), {
    muscleGroup: alternative['muscle_group'],
    video: videoOf(alternative),
    note: alternative['notes'],
  });
  return { exercise, note: null };
}

/**
 * The swaps and custom exercises of an export, each "from this day on". The old app keyed a swap
 * by the name of the exercise; here it lands on every slot of the program that holds it
 * (the app's `importLegacyChanges`).
 */
export function swapsOf(
  alternatives: unknown,
  index: OldAppIndex,
  { warnings, read }: { warnings: string[]; read: ReadMoment },
): BackupSlotChange[] {
  return Object.entries(isEntry(alternatives) ? alternatives : {}).flatMap(([name, data]) => {
    const slots = slotsOf(index, name);
    if (slots.length === 0) {
      warnings.push(`Swap of "${name}" skipped: the program has no such exercise`);
      return [];
    }
    return changesOf(data).flatMap((change) =>
      slots.map(({ slot, day }): BackupSlotChange => {
        const patch = patchOf(change['alternative'], index, warnings);
        const changed = read(change['updatedAt']);
        return {
          slot,
          cycle: whole(change['appliedFromCycle']) ?? 1,
          week: weekNumberOf(change['appliedFromWeek']) ?? 1,
          day: index.dayIdOf(change['appliedFromDay']) ?? day,
          ...(patch !== null && { patch: patch as JsonObject }),
          ...(changed !== null && { changedAt: textOf(changed.at) }),
        };
      }),
    );
  });
}
