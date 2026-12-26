import type { BackupExercise, BackupProgram } from '../../backup/backup-format.js';
import { weekKindOf } from '../../plan/week-kind.js';
import { jsonEqual } from '../../sync/json-equal.js';
import { PLAN_FORMAT, PLAN_VERSION, type PlanFile } from '../plan-file.js';
import { alternativeName, alternativesOf, LegacyCatalog } from './catalog.js';
import {
  entries,
  isEntry,
  nameOf,
  present,
  readWeeks,
  text,
  whole,
  type Entry,
  type LegacyWeek,
} from './read.js';
import { plannedSets } from './sets.js';
import { slugify, SlugRegistry, Tally } from './tally.js';

/**
 * A program of SoreToday v2 (every week written out in full) as one of today: base days plus what
 * changes week by week. The rules are the app's (`app/lib/domain/legacy/legacy_program_importer.dart`),
 * pinned by the shared cases in `fixtures/legacy-program.json`: any week and day of the result
 * prescribes what the v2 file did.
 */
export interface LegacyImport {
  program: Entry & { id: string; name: string };
  exercises: BackupExercise[];
  /** What could not be carried over one to one. */
  warnings: string[];
}

/** Whether a JSON file is a v2 program: its name and its weeks by name. */
export const isLegacyProgram = (json: unknown): json is Entry =>
  isEntry(json) && typeof json['program_name'] === 'string' && isEntry(json['weeks']);

const WEEKDAYS = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

interface WeekDraft {
  dayNames: Record<string, string>;
  order: Record<string, string[]>;
  patches: Record<string, Entry>;
}

/** An exercise as one week has it: where in the day, and its slot's fields. */
interface Variant {
  position: number;
  fields: Entry;
}

/** Fields to change to get from `base` to `variant`; null takes one off. */
function diff(base: Entry, variant: Entry): Entry {
  const keys = new Set([...Object.keys(base), ...Object.keys(variant)]);
  return Object.fromEntries(
    [...keys]
      .filter((key) => !jsonEqual(base[key], variant[key]))
      .map((key) => [key, variant[key] ?? null]),
  );
}

class LegacyImporter {
  private readonly weeks: LegacyWeek[];
  private readonly catalog: LegacyCatalog;
  private readonly drafts: WeekDraft[];
  private readonly techniqueIds = new SlugRegistry();
  private readonly usedTechniques = new Set<string>();
  private readonly warnings: string[] = [];

  constructor(private readonly json: Entry) {
    this.weeks = readWeeks(json);
    this.catalog = new LegacyCatalog(this.weeks.flatMap((w) => w.days.flatMap((d) => d.entries)));
    this.drafts = this.weeks.map(() => ({ dayNames: {}, order: {}, patches: {} }));
  }

  run(): LegacyImport {
    const dayCount = Math.max(0, ...this.weeks.map((week) => week.days.length));
    const days = Array.from({ length: dayCount }, (_, index) => this.buildDay(index));
    const name = text(this.json['program_name']) ?? '';
    for (const exercise of this.catalog.videoConflicts)
      this.warnings.push(`"${exercise}" has more than one video link; kept the most used`);
    const techniques = this.techniques();
    const weeks = this.weeks.map((week, index) => this.weekOf(week, this.drafts[index]!));
    const schedule = this.schedule();
    const program = present({
      id: text(this.json['program_id']) ?? slugify(name),
      name,
      version: text(this.json['version']),
      shortDescription: text(this.json['short_description']),
      description: text(this.json['program_description']),
      techniques: techniques.length > 0 ? techniques : undefined,
      schedule: schedule.length > 0 ? schedule : undefined,
      days,
      weeks: weeks.length > 0 ? weeks : undefined,
    }) as LegacyImport['program'];
    return { program, exercises: this.catalog.exercises, warnings: this.warnings };
  }

  /** v2 had only the subtitle; the kind is written out, so it stays when the block is renamed. */
  private weekOf(week: LegacyWeek, draft: WeekDraft): Entry {
    const kind = weekKindOf({ label: week.label });
    const filled = (map: object) => (Object.keys(map).length > 0 ? map : undefined);
    return present({
      label: week.label,
      note: week.note,
      kind: kind === 'normal' ? undefined : kind,
      dayNames: filled(draft.dayNames),
      order: filled(draft.order),
      patches: filled(draft.patches),
    });
  }

  private buildDay(dayIndex: number): Entry {
    const dayId = `d${dayIndex + 1}`;
    const names = new Tally<string>();
    const variants = new Map<string, Map<number, Variant>>();
    this.weeks.forEach((week, weekIndex) => {
      const day = week.days[dayIndex];
      if (day === undefined) {
        this.warnings.push(`Week ${weekIndex + 1} has no day ${dayIndex + 1}`);
        return;
      }
      names.add(day.name);
      day.entries.forEach((entry, position) => {
        const name = nameOf(entry);
        const byWeek = variants.get(name) ?? new Map<number, Variant>();
        variants.set(name, byWeek);
        if (byWeek.has(weekIndex)) this.warnings.push(`"${name}" is listed twice in ${day.name}`);
        byWeek.set(weekIndex, { position, fields: this.slotFields(entry) });
      });
    });
    const slots = this.buildSlots(dayId, variants);
    this.recordOrder(dayId, dayIndex, slots);
    const baseName = names.top ?? `Day ${dayIndex + 1}`;
    this.weeks.forEach((week, weekIndex) => {
      const name = week.days[dayIndex]?.name;
      if (name !== undefined && name !== baseName) this.drafts[weekIndex]!.dayNames[dayId] = name;
    });
    return { id: dayId, name: baseName, ...(slots.length > 0 && { slots }) };
  }

  /**
   * One slot per exercise of the day: its most frequent prescription as the base, every other week
   * as a patch. Ordered by average position.
   */
  private buildSlots(dayId: string, variants: Map<string, Map<number, Variant>>): Entry[] {
    const placed = [...variants].map(([name, byWeek]) => {
      const tally = new Tally<Entry>();
      for (const { fields } of byWeek.values()) tally.add(fields);
      const base = tally.top!;
      const id = `${dayId}.${this.catalog.idOf(name)}`;
      for (const [weekIndex, { fields }] of byWeek) {
        const patch = diff(base, fields);
        if (Object.keys(patch).length > 0) this.drafts[weekIndex]!.patches[id] = patch;
      }
      const everyWeek = byWeek.size === this.weeks.length;
      const positions = [...byWeek.values()].map(({ position }) => position);
      return {
        at: positions.reduce((sum, position) => sum + position, 0) / positions.length,
        slot: {
          id,
          ...base,
          ...(!everyWeek && { weeks: [...byWeek.keys()].map((index) => index + 1) }),
        } as Entry,
      };
    });
    return placed.sort((a, b) => a.at - b.at).map(({ slot }) => slot);
  }

  /** Notes the week's slot order where it differs from the base order. */
  private recordOrder(dayId: string, dayIndex: number, slots: readonly Entry[]): void {
    this.weeks.forEach((week, weekIndex) => {
      const day = week.days[dayIndex];
      if (day === undefined) return;
      const wanted = day.entries.map((entry) => `${dayId}.${this.catalog.idOf(nameOf(entry))}`);
      const natural = slots
        .filter(({ weeks }) => !Array.isArray(weeks) || weeks.includes(weekIndex + 1))
        .map(({ id }) => String(id));
      if (!jsonEqual(wanted, natural)) this.drafts[weekIndex]!.order[dayId] = wanted;
    });
  }

  /** The slot's fields without its id. */
  private slotFields(entry: Entry): Entry {
    const name = nameOf(entry);
    const note = text(entry['notes']) ?? '';
    const substitutes = alternativesOf(entry).map(alternativeName);
    const technique = text(entry['last-intensity-technique']);
    if (technique !== undefined) this.usedTechniques.add(technique);
    const input = text(entry['sets_input_mode']) ?? 'numeric';
    const usual = jsonEqual(substitutes, this.catalog.substitutionsOf(name));
    return present({
      exercise: this.catalog.idOf(name),
      ...plannedSets(entry),
      technique: technique === undefined ? undefined : this.techniqueIds.idOf(technique),
      note: note === this.catalog.noteOf(name) ? undefined : note,
      restNote: text(entry['rest']),
      input: input === 'numeric' ? undefined : input,
      superset: text(entry['superset-group']),
      supersetRest: whole(entry['superset-rest-seconds']),
      subs: usual ? undefined : substitutes.map((other) => this.catalog.idOf(other)),
    });
  }

  private techniques(): Entry[] {
    const defined = entries(this.json['Last-Set Intensity Techniques']).filter(
      (technique) => text(technique['Name']) !== undefined,
    );
    const names = new Set(defined.map((technique) => text(technique['Name'])));
    return [
      ...defined.map((technique) =>
        present({
          id: this.techniqueIds.idOf(text(technique['Name'])!),
          name: text(technique['Name']),
          description: text(technique['Description']),
        }),
      ),
      ...[...this.usedTechniques]
        .filter((name) => !names.has(name))
        .map((name) => ({ id: this.techniqueIds.idOf(name), name })),
    ];
  }

  private schedule(): Entry[] {
    return entries(this.json['weekly_schedule']).flatMap((entry) => {
      const weekday = WEEKDAYS.indexOf((text(entry['day']) ?? '').toLowerCase());
      if (weekday < 0) {
        this.warnings.push(`Unknown weekday "${String(entry['day'])}" in the schedule`);
        return [];
      }
      const dayName = text(entry['workout_day']);
      const day = dayName === undefined ? undefined : this.dayIdNamed(dayName);
      if (dayName !== undefined && day === undefined)
        this.warnings.push(`Schedule points to an unknown day "${dayName}"`);
      return [present({ weekday: weekday + 1, day })];
    });
  }

  private dayIdNamed(name: string): string | undefined {
    for (const week of this.weeks) {
      const index = week.days.findIndex((day) => day.name === name);
      if (index >= 0) return `d${index + 1}`;
    }
    return undefined;
  }
}

export const importLegacyProgram = (json: Entry): LegacyImport => new LegacyImporter(json).run();

/** `id`, or `id-2`, `id-3`… when the account has a program under it: importing never overwrites. */
export function freeId(id: string, taken: ReadonlySet<string>): string {
  let free = id;
  for (let n = 2; taken.has(free); n += 1) free = `${id}-${n}`;
  return free;
}

/** The v2 program as a plan file, ready to be taken into an account. */
export function legacyPlan(json: Entry, at: string): { plan: PlanFile; warnings: string[] } {
  const { program, exercises, warnings } = importLegacyProgram(json);
  const plan: PlanFile = {
    format: PLAN_FORMAT,
    kind: 'program',
    version: PLAN_VERSION,
    exportedAt: at,
    name: program.name,
    exercises,
    programs: [{ program: program as BackupProgram['program'] }],
  };
  return { plan, warnings };
}
