import type { PlanFile } from '../api/types';
import { parseProgramFile } from './programImport';
import { countOfPrograms, countOfRoutines } from '../text/counts';
import { t } from '../text/text';

/** Marks a plan file of Sore Today (the app's `soretoday.plan`, ADR 0004). */
export const PLAN_FORMAT = 'soretoday.plan';

/** What `/v1/plan-imports` takes in: a plan file, or a program of the first Sore Today (v2). */
export type PlanImport = { plan: PlanFile } | { legacy: Record<string, unknown> };

/** A program file of the first Sore Today: `program_name` and every week written out. */
function isLegacy(value: unknown): value is Record<string, unknown> {
  if (value === null || typeof value !== 'object') return false;
  const { program_name: name, weeks } = value as { program_name?: unknown; weeks?: unknown };
  return typeof name === 'string' && weeks !== null && typeof weeks === 'object';
}

/** Reads a file chosen for import; the server turns an old program into one of today. */
export function importOfFile(text: string, newProgramId: string, at: Date): PlanImport {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new Error(t('This file is not valid JSON'));
  }
  return isLegacy(parsed) ? { legacy: parsed } : { plan: planOfFile(text, newProgramId, at) };
}

/**
 * Reads a file chosen for import: a plan file as it is, or an older program JSON of the web
 * editor wrapped into a plan file of one program under `newProgramId`.
 */
export function planOfFile(text: string, newProgramId: string, at: Date): PlanFile {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    throw new Error(t('This file is not valid JSON'));
  }
  if (parsed !== null && typeof parsed === 'object' && 'format' in parsed) {
    const format = (parsed as { format: unknown }).format;
    if (format === PLAN_FORMAT) return parsed as PlanFile;
    if (format === 'soretoday.backup')
      throw new Error(t('This is a whole backup; restore it on the Sync page instead'));
  }
  const program = parseProgramFile(text, newProgramId);
  return {
    format: PLAN_FORMAT,
    kind: 'program',
    version: 1,
    exportedAt: at.toISOString(),
    name: program.name,
    exercises: [],
    programs: [{ program }] as PlanFile['programs'],
  };
}

const ownExercises = (count: number): string =>
  t('{count, plural, one{{count} exercise of its own} other{{count} exercises of its own}}', {
    count,
  });

/** What a file brings: "4 routines, 2 exercises of its own". */
export function contentsOf(source: PlanImport): { name: string | null; counts: string } {
  if ('legacy' in source)
    return { name: String(source.legacy['program_name']), counts: countOfPrograms(1) };
  const { name, programs = [], routines = [], exercises = [] } = source.plan;
  const parts = [
    programs.length > 0 && countOfPrograms(programs.length),
    routines.length > 0 && countOfRoutines(routines.length),
    exercises.length > 0 && ownExercises(exercises.length),
  ].filter(Boolean);
  return { name: name?.trim() || null, counts: parts.join(', ') };
}

/** `plan-push-day-2026-12-21.json`, as the app names a plan file. */
export function planFileName(name: string, kind: string, at: Date): string {
  const slug = name
    .normalize('NFKD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
  const two = (value: number) => String(value).padStart(2, '0');
  const day = `${at.getFullYear()}-${two(at.getMonth() + 1)}-${two(at.getDate())}`;
  return `plan-${slug || kind}-${day}.json`;
}
