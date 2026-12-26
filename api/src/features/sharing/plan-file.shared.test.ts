import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { decodePlanFile, PlanFileError } from '../../engine/plan-file/plan-file.js';

/** The plan files the app reads too (`fixtures/plan-files`); the app is the reference. */
const folder = new URL('../../../../fixtures/plan-files/', import.meta.url);
const read = (name: string): unknown => JSON.parse(readFileSync(new URL(name, folder), 'utf8'));

interface Case {
  name: string;
  file?: string;
  document?: unknown;
  problem: string | null;
  read?: {
    kind: string;
    name: string | null;
    programs: string[];
    routines: string[];
    folders: string[];
    exercises: string[];
  };
}

const { cases } = read('cases.json') as { cases: Case[] };

function problemOf(document: unknown): string | null {
  try {
    decodePlanFile(document);
    return null;
  } catch (error) {
    if (error instanceof PlanFileError) return error.problem;
    throw error;
  }
}

describe('plan files on the shared cases', () => {
  it.each(cases)('$name', (entry) => {
    const document = entry.file === undefined ? entry.document : read(entry.file);
    expect(problemOf(document)).toBe(entry.problem);
    if (entry.read === undefined) return;
    const plan = decodePlanFile(document);
    expect({
      kind: plan.kind,
      name: plan.name ?? null,
      programs: (plan.programs ?? []).map((entry) => entry.program.id),
      routines: (plan.routines ?? []).map((entry) => entry.routine.id),
      folders: (plan.routineFolders ?? []).map((folder) => folder.id),
      exercises: plan.exercises.map((exercise) => exercise.id),
    }).toEqual(entry.read);
  });

  it('reads a fixture back as it was written', () => {
    for (const file of ['program.json', 'routines-folder.json']) {
      expect(decodePlanFile(read(file))).toEqual(read(file));
    }
  });
});
