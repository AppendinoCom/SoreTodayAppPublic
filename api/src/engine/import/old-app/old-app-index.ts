import type { BackupExercise } from '../../backup/backup-format.js';
import { isEntry, text } from '../../plan-file/legacy/read.js';
import { SlugRegistry } from '../../plan-file/legacy/tally.js';
import { programDays, records, type JsonRecord } from '../../plan/program-day.js';

/** What an export says about an exercise next to its name. */
export interface ExerciseFacts {
  muscleGroup?: unknown;
  video?: unknown;
  note?: unknown;
  subs?: string[];
}

const filled = (value: unknown): string | undefined =>
  typeof value === 'string' && value.trim() !== '' ? value : undefined;

/** The number in `Week 3`; null when there is none. */
export function weekNumberOf(week: unknown): number | null {
  const digits = /\d+/.exec(String(week ?? ''))?.[0];
  return digits === undefined ? null : Number.parseInt(digits, 10);
}

/**
 * The ids of a converted program by the names an export of the old SoreToday uses for them
 * (exercise names, `Week 3`, `Day 2: Upper`), and the exercises it mentions that the program does
 * not have (the app's `LegacyIndex`).
 */
export class OldAppIndex {
  /** Exercises of the export that are not in the program. */
  readonly extras: BackupExercise[] = [];
  private readonly ids = new SlugRegistry();
  private readonly known = new Set<string>();
  private readonly dayIds = new Map<string, string>();

  constructor(
    readonly program: JsonRecord & { id: string },
    readonly exercises: readonly BackupExercise[],
  ) {
    for (const { id, name } of exercises) {
      this.ids.seed(name, id);
      this.known.add(name);
    }
    for (const day of programDays(program)) this.dayIds.set(String(day['name']), String(day['id']));
    for (const week of records(program['weeks'])) {
      const names = isEntry(week['dayNames']) ? Object.entries(week['dayNames']) : [];
      for (const [dayId, name] of names)
        if (!this.dayIds.has(String(name))) this.dayIds.set(String(name), dayId);
    }
  }

  dayIdOf(name: unknown): string | null {
    return this.dayIds.get(text(name) ?? '') ?? null;
  }

  /** Id of the exercise, which becomes one of the extras when the program does not know it. */
  exerciseIdOf(name: string, facts: ExerciseFacts = {}): string {
    const id = this.ids.idOf(name);
    if (this.known.has(name)) return id;
    this.known.add(name);
    const muscles = (text(facts.muscleGroup) ?? '')
      .split('/')
      .map((muscle) => muscle.trim())
      .filter((muscle) => muscle !== '');
    const video = filled(facts.video);
    const note = filled(facts.note);
    const { subs = [] } = facts;
    this.extras.push({
      ...{ id, name },
      ...(muscles.length > 0 && { muscles }),
      ...(video !== undefined && { video }),
      ...(note !== undefined && { note }),
      ...(subs.length > 0 && { subs }),
    });
    return id;
  }
}
