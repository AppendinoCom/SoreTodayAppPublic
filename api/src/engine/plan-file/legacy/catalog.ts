import type { BackupExercise } from '../../backup/backup-format.js';
import { entries, nameOf, text, type Entry } from './read.js';
import { SlugRegistry, Tally } from './tally.js';

/** Alternatives of a v2 exercise entry. */
export const alternativesOf = (entry: Entry): Entry[] => entries(entry['alternatives']);

export const alternativeName = (alternative: Entry): string =>
  text(alternative['name']) ?? text(alternative['exercise name']) ?? '';

class ExerciseStats {
  readonly notes = new Tally<string>();
  readonly muscles = new Tally<string>();
  readonly mainVideos = new Tally<string>();
  readonly alternativeVideos = new Tally<string>();
  readonly substitutions = new Tally<string[]>();
}

const count = (tally: Tally<string>, value: unknown): void => {
  if (typeof value === 'string' && value !== '') tally.add(value);
};

/**
 * Exercises of a v2 program, one per name. v2 repeats the note, the video and the alternatives in
 * every week; the most frequent value of each is the exercise's own.
 */
export class LegacyCatalog {
  private readonly ids = new SlugRegistry();
  private readonly stats = new Map<string, ExerciseStats>();

  constructor(all: readonly Entry[]) {
    for (const entry of all) {
      const stats = this.statsOf(nameOf(entry));
      stats.notes.add(text(entry['notes']) ?? '');
      count(stats.muscles, entry['muscle_group']);
      count(stats.mainVideos, entry['youtube url']);
      const alternatives = alternativesOf(entry);
      stats.substitutions.add(alternatives.map(alternativeName));
      for (const alternative of alternatives) {
        const other = this.statsOf(alternativeName(alternative));
        count(other.muscles, alternative['muscle_group']);
        count(other.alternativeVideos, alternative['youtube url'] ?? alternative['youtube_url']);
      }
    }
  }

  idOf(name: string): string {
    return this.ids.idOf(name);
  }

  /** Default note of the exercise; empty when it has none. */
  noteOf(name: string): string {
    return this.stats.get(name)?.notes.top ?? '';
  }

  /** Names of the exercise's usual alternatives. */
  substitutionsOf(name: string): string[] {
    return this.stats.get(name)?.substitutions.top ?? [];
  }

  /** Exercises whose video link differs between weeks or days. */
  get videoConflicts(): string[] {
    return [...this.stats].filter(([, s]) => s.mainVideos.distinct > 1).map(([name]) => name);
  }

  get exercises(): BackupExercise[] {
    return [...this.stats].map(([name, stats]) => {
      const muscles = (stats.muscles.top ?? '')
        .split('/')
        .map((muscle) => muscle.trim())
        .filter((muscle) => muscle !== '');
      const video = stats.mainVideos.top ?? stats.alternativeVideos.top;
      const note = stats.notes.top ?? '';
      const subs = this.substitutionsOf(name).map((other) => this.idOf(other));
      return {
        id: this.idOf(name),
        name,
        ...(muscles.length > 0 && { muscles }),
        ...(video !== undefined && { video }),
        ...(note !== '' && { note }),
        ...(subs.length > 0 && { subs }),
      };
    });
  }

  private statsOf(name: string): ExerciseStats {
    this.idOf(name);
    let stats = this.stats.get(name);
    if (stats === undefined) {
      stats = new ExerciseStats();
      this.stats.set(name, stats);
    }
    return stats;
  }
}
