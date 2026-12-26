import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { AppBackup } from '../../engine/backup/backup-format.js';
import { SAMPLE_BACKUP } from '../../engine/backup/sample-backup.js';
import { planToBatch, rekeyPlan, shareIdPrefix } from '../../engine/plan-file/plan-copy.js';
import { decodePlanFile, type PlanFile } from '../../engine/plan-file/plan-file.js';
import {
  NothingToPlanError,
  programPlan,
  routinesPlan,
  usedExercises,
} from '../../engine/plan-file/plan-of-backup.js';
import { planExerciseIds, summarizePlan } from '../../engine/plan-file/plan-summary.js';

const fixture = (name: string): PlanFile =>
  decodePlanFile(
    JSON.parse(
      readFileSync(new URL(`../../../../fixtures/plan-files/${name}`, import.meta.url), 'utf8'),
    ),
  );

/** A backup holding exactly what the program fixture was made of. */
function backupOf(plan: PlanFile, extra: Partial<AppBackup> = {}): AppBackup {
  return {
    ...SAMPLE_BACKUP,
    exercises: [...plan.exercises, { id: 'lib.0025', name: 'Bench', source: 'library' }],
    programs: (plan.programs ?? []).map((entry) => ({ ...entry, run: undefined })),
    routines: plan.routines ?? [],
    routineFolders: plan.routineFolders ?? [],
    ...extra,
  };
}

describe('plans of the lifter data', () => {
  it('writes the program fixture from the same data, as the app does', () => {
    const plan = fixture('program.json');
    expect(programPlan(backupOf(plan), 'own.upper-lower', plan.exportedAt)).toEqual(plan);
  });

  it('writes a folder of routines with its folder and name', () => {
    const plan = fixture('routines-folder.json');
    const backup = backupOf(plan, {
      routines: [
        ...(plan.routines ?? []),
        {
          routine: { id: 'other', name: 'Other' },
          createdAt: plan.exportedAt,
          updatedAt: plan.exportedAt,
        },
      ],
    });
    expect(routinesPlan(backup, { folderId: 'folder-home' }, plan.exportedAt)).toEqual(plan);
  });

  it('writes routines picked one by one without a folder, named after a single one', () => {
    const plan = fixture('routines-folder.json');
    const picked = routinesPlan(backupOf(plan), { routineIds: ['routine-core'] }, plan.exportedAt);
    expect(picked.name).toBe('Core Finisher');
    expect(picked.routineFolders).toBeUndefined();
    expect(picked.routines?.map((entry) => entry.folderId)).toEqual([undefined]);
  });

  it('refuses a plan of nothing', () => {
    const plan = fixture('routines-folder.json');
    expect(() => routinesPlan(backupOf(plan), { folderId: 'nope' }, plan.exportedAt)).toThrow(
      NothingToPlanError,
    );
    expect(() => programPlan(backupOf(plan), 'nope', plan.exportedAt)).toThrow(NothingToPlanError);
  });

  it('brings substitutes of an exercise, but not their own substitutes, nor the library', () => {
    const used = usedExercises(
      ['a', 'lib.1'],
      [
        { id: 'a', name: 'A', subs: ['b'] },
        { id: 'b', name: 'B', subs: ['c'] },
        { id: 'c', name: 'C' },
        { id: 'lib.1', name: 'L', source: 'library' },
      ],
    );
    expect(used.map((exercise) => exercise.id)).toEqual(['a', 'b']);
  });
});

describe('copies of a plan', () => {
  it('moves the program, routines and folders under the share, not slots or exercises', () => {
    const plan = rekeyPlan(fixture('routines-folder.json'), shareIdPrefix('abc'));
    expect(plan.routines?.map((entry) => [entry.routine.id, entry.folderId])).toEqual([
      ['s.abc.routine-home-full', 's.abc.folder-home'],
      ['s.abc.routine-core', 's.abc.folder-home'],
    ]);
    expect(plan.routineFolders?.[0]?.id).toBe('s.abc.folder-home');
    const slots = plan.routines?.[0]?.routine['slots'] as { id: string }[];
    expect(slots[0]?.id).toBe('routine-home-full.1');
    expect(rekeyPlan(plan, shareIdPrefix('abc'))).toEqual(plan);
    const program = rekeyPlan(fixture('program.json'), shareIdPrefix('abc'));
    expect(program.programs?.[0]?.program.id).toBe('s.abc.own.upper-lower');
  });

  it('adds only new exercises and puts routines and folders after the own ones', () => {
    const plan = fixture('routines-folder.json');
    const { batch, counts } = planToBatch(plan, {
      at: '2026-12-21T12:00:00.000Z',
      knownExercises: new Set(['own.towel-row']),
      routineStart: 4,
      folderStart: 2,
    });
    expect(counts).toEqual({ programs: 0, routines: 2, folders: 1, exercises: 0 });
    expect(batch.exercises).toEqual([]);
    expect(batch.routines?.map((row) => row.data['sort_order'])).toEqual([4, 5]);
    expect(batch.routines?.[0]?.data['created_at']).toBe('2026-12-21T12:00:00.000Z');
    expect(batch.routine_folders?.map((row) => row.data['sort_order'])).toEqual([2]);
  });

  it('keeps the shared program as the original of the copy', () => {
    const plan = fixture('program.json');
    const { batch, counts } = planToBatch(plan, {
      at: '2026-12-21T12:00:00.000Z',
      knownExercises: new Set(),
      routineStart: 0,
      folderStart: 0,
    });
    expect(counts.exercises).toBe(2);
    expect(batch.programs?.[0]?.data['original']).toEqual(plan.programs?.[0]?.program);
    expect(batch.program_runs).toEqual([]);
  });
});

describe('summaries of a plan', () => {
  it('counts days, weeks and exercises and names the muscles trained most', () => {
    const muscles: Record<string, string[]> = {
      'lib.0025': ['Chest'],
      'lib.0027': ['Lats'],
      'own.landmine-press': ['Front Delts'],
      'lib.0032': ['Glutes'],
      'lib.1459': ['Hamstrings', 'Glutes'],
      'lib.0472': ['Abs'],
    };
    const summary = summarizePlan(fixture('program.json'), (id) => muscles[id] ?? []);
    expect(summary).toEqual({
      days: 2,
      days_per_week: { fewest: 2, most: 2 },
      weeks: 4,
      exercises: 6,
      muscles: ['Glutes', 'Abs', 'Chest', 'Front Delts'],
    });
  });

  it('names every exercise a plan uses once, week swaps included', () => {
    expect(planExerciseIds(fixture('program.json'))).toContain('own.towel-row');
  });
});
