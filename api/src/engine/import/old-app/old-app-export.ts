import type {
  BackupExercise,
  BackupNote,
  BackupPosition,
  BackupSlotChange,
  BackupWorkout,
  JsonObject,
} from '../../backup/backup-format.js';
import type { TimeZone } from '../../calendar/time-zone.js';
import { importLegacyProgram, isLegacyProgram } from '../../plan-file/legacy/legacy-program.js';
import { entries, isEntry, text, whole, type Entry } from '../../plan-file/legacy/read.js';
import { OldAppIndex, weekNumberOf } from './old-app-index.js';
import { momentReader, textOf, type ReadMoment } from './old-app-moment.js';
import { settingsOf } from './old-app-settings.js';
import { swapsOf } from './old-app-swaps.js';
import { workoutsOf } from './old-app-workouts.js';

/**
 * Everything an export of the old SoreToday app ("Export progress") holds, in the shapes of a
 * backup of this app. The rules are the app's (`app/lib/domain/legacy/legacy_history_importer.dart`),
 * pinned by the shared cases in `fixtures/old-app-export.json`.
 */
export interface OldAppHistory {
  program: JsonObject & { id: string; name: string };
  /** Those of the program, then those only the log, a note or a swap mentions. */
  exercises: BackupExercise[];
  /** The cycle the run is in. */
  cycle: number;
  /** Swaps and custom exercises applied to the run. */
  changes: BackupSlotChange[];
  /** Oldest first. */
  workouts: BackupWorkout[];
  notes: BackupNote[];
  /** Exercise id to the moment the lifter began its progress anew. */
  progressResets: Record<string, string>;
  settings: JsonObject;
  /** What could not be carried over one to one. */
  warnings: string[];
  /** Sets and notes without a date, which stay out. */
  skipped: number;
}

export const isOldAppExport = (json: unknown): json is Entry & { program: Entry } =>
  isEntry(json) && isLegacyProgram(json['program']);

function notePosition(note: Entry, index: OldAppIndex): BackupPosition | null {
  const day = index.dayIdOf(note['day']);
  const week = weekNumberOf(note['week']);
  if (day === null || week === null) return null;
  return { program: index.program.id, cycle: whole(note['cycle']) ?? 1, week, day };
}

function notesOf(json: unknown, index: OldAppIndex, read: ReadMoment) {
  let skipped = 0;
  const notes = Object.entries(isEntry(json) ? json : {}).flatMap(([name, list]) =>
    entries(list).flatMap((note): BackupNote[] => {
      const written = read(note['date']);
      const body = text(note['text']);
      if (written === null || body === undefined) {
        skipped += 1;
        return [];
      }
      const edited = read(note['editedAt']);
      const position = notePosition(note, index);
      return [
        {
          ...{ exercise: index.exerciseIdOf(name), text: body, createdAt: textOf(written.at) },
          ...(edited !== null && { editedAt: textOf(edited.at) }),
          ...(position !== null && { position }),
        },
      ];
    }),
  );
  return { notes, skipped };
}

/** The old app marked where progress begins anew on the logged sets of the exercise. */
function resetsOf(logs: unknown, index: OldAppIndex, read: ReadMoment): Record<string, string> {
  const resets = new Map<string, number>();
  for (const [name, sets] of Object.entries(isEntry(logs) ? logs : {}))
    for (const set of entries(sets)) {
      const reset = read(set['progressReferenceResetAt']);
      if (reset === null) continue;
      const id = index.exerciseIdOf(name);
      resets.set(id, Math.max(reset.at, resets.get(id) ?? -Infinity));
    }
  return Object.fromEntries([...resets].map(([id, at]) => [id, textOf(at)]));
}

export function readOldAppExport(json: Entry & { program: Entry }, zone: TimeZone): OldAppHistory {
  const imported = importLegacyProgram(json.program);
  const program = imported.program as OldAppHistory['program'];
  const warnings = [...imported.warnings];
  const read = momentReader(zone);
  const index = new OldAppIndex(program, imported.exercises);
  const changes = swapsOf(json['exerciseAlternatives'], index, { warnings, read });
  const log = workoutsOf(json, index, { changes, warnings, read });
  const { notes, skipped } = notesOf(json['exerciseNotes'], index, read);
  const progressResets = resetsOf(json['logs'], index, read);
  return {
    ...{ program, changes, notes, progressResets, warnings },
    workouts: log.workouts,
    skipped: log.skipped + skipped,
    cycle: Math.max(1, whole(json['cycleCount']) ?? 1),
    exercises: [...imported.exercises, ...index.extras],
    settings: settingsOf(json),
  };
}
