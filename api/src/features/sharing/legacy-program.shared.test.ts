import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { resolveProgramDay } from '../../engine/plan/program-day.js';
import { plannedSetsOf } from '../../engine/plan/planned-sets.js';
import {
  importLegacyProgram,
  isLegacyProgram,
} from '../../engine/plan-file/legacy/legacy-program.js';

type Json = Record<string, unknown>;

const read = (path: string): unknown =>
  JSON.parse(readFileSync(new URL(`../../../../${path}`, import.meta.url), 'utf8'));
const { cases } = read('fixtures/legacy-program.json') as {
  cases: { name: string; legacy: Json; program: Json; warnings: string[] }[];
};

describe('a v2 program, the same as in the app', () => {
  it.each(cases)('$name', ({ legacy, program, warnings }) => {
    const imported = importLegacyProgram(legacy);
    const { exercises, ...plan } = program;
    expect(imported.program).toEqual(plan);
    expect(imported.exercises).toEqual(exercises);
    expect([...imported.warnings].sort()).toEqual([...warnings].sort());
  });

  it('is told by its name and its weeks', () => {
    expect(isLegacyProgram(cases[0]!.legacy)).toBe(true);
    expect(isLegacyProgram({ name: 'New', days: [] })).toBe(false);
    expect(isLegacyProgram({ program_name: 'X', weeks: [] })).toBe(false);
  });
});

const text = (value: unknown) =>
  value === undefined || value === null ? null : String(value).trim();
const list = (value: unknown) => (Array.isArray(value) ? (value as Json[]) : []);

/** What a v2 entry prescribes, in a shape a resolved slot can be compared with. */
const legacyView = (entry: Json) => ({
  name: entry['exercise name'],
  warmups: list(entry['warm-up-sets']).map((s) => [
    text(s['reps']),
    s['intensity'],
    s['rest-seconds'],
  ]),
  working: list(entry['working-sets']).map((s) => [
    text(s['rep-range']),
    s['rir'],
    s['rest-seconds'],
  ]),
  extensions: list(entry['last-intensity-sets']).length,
  technique: entry['last-intensity-technique'] ?? null,
  notes: entry['notes'] ?? '',
  superset: entry['superset-group'] ?? null,
  alternatives: list(entry['alternatives']).map((a) => a['name'] ?? a['exercise name']),
});

const REAL = ['Custom-Program-Template.json'];

/** Real v2 programs: every week and day must prescribe exactly what the original file did. */
describe.each(REAL)('%s', (file) => {
  const legacy = read(`app/test/fixtures/legacy/${file}`) as Json & { weeks: Record<string, Json> };
  const { program, exercises } = importLegacyProgram(legacy);
  const byId = new Map(exercises.map((exercise) => [exercise.id, exercise]));
  const techniques = new Map(list(program['techniques']).map((t) => [t['id'], t['name']]));

  const slotView = (slot: Json) => {
    const exercise = byId.get(String(slot['exercise']))!;
    const sets = plannedSetsOf(slot);
    const of = (type: string) => sets.filter((set) => set.type === type);
    const subs = (slot['subs'] as string[] | undefined) ?? exercise.subs ?? [];
    return {
      name: exercise.name,
      warmups: of('warmup').map((s) => [text(s['reps']), s['intensity'], s['rest']]),
      working: of('working').map((s) => [text(s['reps']), s['rir'], s['rest']]),
      extensions: sets.length - of('warmup').length - of('working').length,
      technique: techniques.get(slot['technique']) ?? null,
      notes: slot['note'] ?? exercise.note ?? '',
      superset: slot['superset'] ?? null,
      alternatives: subs.map((id) => byId.get(id)!.name),
    };
  };

  it('resolves to the original prescription', () => {
    let compared = 0;
    Object.values(legacy.weeks).forEach((week, weekIndex) => {
      const days = Object.entries(week).filter(([, day]) => Array.isArray(day));
      days.forEach(([name, entries], dayIndex) => {
        const day = resolveProgramDay(program, weekIndex + 1, `d${dayIndex + 1}`);
        expect(day?.name).toBe(name);
        expect(day?.slots.map(slotView)).toEqual(list(entries).map(legacyView));
        compared += list(entries).length;
      });
    });
    expect(compared).toBeGreaterThan(0);
  });
});
