import { describe, expect, it } from 'vitest';
import { backupToBatch } from './backup-to-rows.js';
import { rowsToBackup, type SyncedRows } from './rows-to-backup.js';
import { SAMPLE_BACKUP } from './sample-backup.js';

describe('backup and rows', () => {
  it('turns a backup into rows and back unchanged', () => {
    const batch = backupToBatch(SAMPLE_BACKUP);
    expect(rowsToBackup(batch as SyncedRows, SAMPLE_BACKUP.exportedAt)).toEqual(SAMPLE_BACKUP);
  });

  it('keeps the health store an imported workout came from', () => {
    const backup = {
      ...SAMPLE_BACKUP,
      workouts: SAMPLE_BACKUP.workouts.map((w) =>
        w.id === 'w-free' ? { ...w, importedFrom: 'health_connect' as const } : w,
      ),
    };
    const rows = backupToBatch(backup);
    const free = rows.workouts?.find((w) => w.id === 'w-free');
    expect(free?.data['imported_from']).toBe('health_connect');
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
  });

  it('keeps the note of a workout, and none on one without', () => {
    const backup = {
      ...SAMPLE_BACKUP,
      workouts: SAMPLE_BACKUP.workouts.map((w) =>
        w.id === 'w-free' ? { ...w, note: 'Shoulder fine today' } : w,
      ),
    };
    const rows = backupToBatch(backup);
    expect(rows.workouts?.find((w) => w.id === 'w-free')?.data['note']).toBe('Shoulder fine today');
    expect(rows.workouts?.find((w) => w.id !== 'w-free')?.data['note']).toBeNull();
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
  });

  it('keeps the pauses of a workout, and none on one never paused', () => {
    const backup = {
      ...SAMPLE_BACKUP,
      workouts: SAMPLE_BACKUP.workouts.map((w) =>
        w.id === 'w-free' ? { ...w, pausedSeconds: 420, pausedAt: '2026-12-01T08:40:00.000Z' } : w,
      ),
    };
    const rows = backupToBatch(backup);
    const free = rows.workouts?.find((w) => w.id === 'w-free')?.data;
    expect([free?.['paused_seconds'], free?.['paused_at']]).toEqual([
      420,
      '2026-12-01T08:40:00.000Z',
    ]);
    const other = rows.workouts?.find((w) => w.id !== 'w-free')?.data;
    expect([other?.['paused_seconds'], other?.['paused_at']]).toEqual([0, null]);
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
  });

  it('keeps the skipped days of a run, and none on a run without', () => {
    const skipped = [{ cycle: 1, week: 1, day: 'd2', at: '2026-12-21T08:00:00.000Z' }];
    const backup = {
      ...SAMPLE_BACKUP,
      programs: SAMPLE_BACKUP.programs.map((p) =>
        p.run === undefined ? p : { ...p, run: { ...p.run, skipped } },
      ),
    };
    const rows = backupToBatch(backup);
    expect(rows.program_runs?.[0]?.data['skipped_days']).toEqual([
      { cycle: 1, week_number: 1, day_id: 'd2', skipped_at: '2026-12-21T08:00:00.000Z' },
    ]);
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
    const none = backupToBatch(SAMPLE_BACKUP);
    expect(none.program_runs?.[0]?.data['skipped_days']).toEqual([]);
    expect(rowsToBackup(none as SyncedRows, SAMPLE_BACKUP.exportedAt)).toEqual(SAMPLE_BACKUP);
  });

  it('keeps the Readiness mark of a workout, and none on an ordinary one', () => {
    // Made-up values only.
    const readiness = { level: 'hold', band: 'moderate', score: 46 };
    const backup = {
      ...SAMPLE_BACKUP,
      workouts: SAMPLE_BACKUP.workouts.map((w) => (w.id === 'w-free' ? { ...w, readiness } : w)),
    };
    const rows = backupToBatch(backup);
    expect(rows.workouts?.find((w) => w.id === 'w-free')?.data['readiness']).toEqual(readiness);
    expect(rows.workouts?.find((w) => w.id !== 'w-free')?.data['readiness']).toBeNull();
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
  });

  it("keeps the lifter's order of an exercise's notes", () => {
    const backup = {
      ...SAMPLE_BACKUP,
      notes: SAMPLE_BACKUP.notes.map((note, index) => ({ ...note, order: index })),
    };
    const rows = backupToBatch(backup);
    expect(rows.exercise_notes?.map((note) => note.data['sort_order'])).toEqual(
      backup.notes.map((_, index) => index),
    );
    expect(rowsToBackup(rows as SyncedRows, backup.exportedAt)).toEqual(backup);
  });

  it('leaves a note never placed without an order', () => {
    const rows = backupToBatch(SAMPLE_BACKUP);
    expect(rows.exercise_notes?.every((note) => note.data['sort_order'] === null)).toBe(true);
    expect(rowsToBackup(rows as SyncedRows, SAMPLE_BACKUP.exportedAt).notes).toEqual(
      SAMPLE_BACKUP.notes,
    );
  });

  it('takes wellness days and check-ins as one row a day, and leaves the score snapshot out of the file', () => {
    const rows = backupToBatch(SAMPLE_BACKUP);
    expect(rows.wellness_days?.map((row) => row.id)).toEqual(['2026-12-04', '2026-12-05']);
    expect(rows.wellness_days?.[1]?.data).toEqual({
      day: '2026-12-05',
      document: { steps: 6100 },
    });
    expect(rows.wellness_check_ins?.[0]?.data).toMatchObject({
      day: '2026-12-05',
      document: { soreness: 2, rested: 4, stress: 2 },
    });
    const withScores = {
      ...rows,
      wellness_days: rows.wellness_days?.map((row) => ({
        ...row,
        data: {
          ...row.data,
          document: { ...(row.data['document'] as object), scores: { algorithm: 1, sleep: 71 } },
        },
      })),
    };
    const numbersOnly = {
      id: '2026-12-06',
      deleted: false,
      data: { day: '2026-12-06', document: { scores: { algorithm: 3 } } },
    };
    const synced = {
      ...withScores,
      wellness_days: [...(withScores.wellness_days ?? []), numbersOnly],
    } as SyncedRows;
    expect(rowsToBackup(synced, SAMPLE_BACKUP.exportedAt).wellnessDays).toEqual(
      SAMPLE_BACKUP.wellnessDays,
    );
  });

  it('makes the same rows from the same backup twice', () => {
    expect(backupToBatch(SAMPLE_BACKUP)).toEqual(backupToBatch(SAMPLE_BACKUP));
  });

  it('never invents an RIR: a set without one stays without one', () => {
    const sets = backupToBatch(SAMPLE_BACKUP).logged_sets ?? [];
    const warmups = sets.filter((set) => set.data['type'] === 'warmup');
    expect(warmups.map((set) => set.data['rir'])).toEqual([null, null]);
  });

  it("keeps a program's original on the server and leaves it out of the file when unchanged", () => {
    const programs = backupToBatch(SAMPLE_BACKUP).programs ?? [];
    const original = (id: string) => programs.find((p) => p.id === id)?.data['original'];
    expect(original('own.two-day')).toBeNull();
    expect(original('own.unused')).toEqual(SAMPLE_BACKUP.programs[1]?.program);
    expect(original('shared.full-body')).toMatchObject({ name: 'Full Body' });
  });

  it('reads a backup from before the week plan and weigh-ins as empty ones', () => {
    const old = { ...SAMPLE_BACKUP };
    delete old.weekPlan;
    delete old.dayMoves;
    delete old.weighIns;
    delete old.bodyMeasurements;
    delete old.plannedSessions;
    const back = rowsToBackup(backupToBatch(old) as SyncedRows, old.exportedAt);
    expect([
      back.weekPlan,
      back.dayMoves,
      back.weighIns,
      back.bodyMeasurements,
      back.plannedSessions,
    ]).toEqual([{}, [], [], [], []]);
  });

  it('keeps body measurements, oldest day first, as rows with their ids', () => {
    const rows = backupToBatch(SAMPLE_BACKUP).body_measurements ?? [];
    expect(rows.map((row) => [row.id, row.data])).toEqual([
      ['bm-1', { day: '2026-12-01', kind: 'body_fat', value: 18.5 }],
      ['bm-2', { day: '2026-12-01', kind: 'waist', value: 84 }],
      ['bm-3', { day: '2026-12-04', kind: 'biceps_left', value: 37.5 }],
    ]);
    const shuffled = {
      ...SAMPLE_BACKUP,
      bodyMeasurements: [...(SAMPLE_BACKUP.bodyMeasurements ?? [])].reverse(),
    };
    const back = rowsToBackup(backupToBatch(shuffled) as SyncedRows, SAMPLE_BACKUP.exportedAt);
    expect(back.bodyMeasurements).toEqual(SAMPLE_BACKUP.bodyMeasurements);
  });
});

describe('routine folders in a backup', () => {
  it('keeps folders in order and the folder of each routine', () => {
    const batch = backupToBatch(SAMPLE_BACKUP);
    expect((batch.routine_folders ?? []).map((row) => [row.id, row.data['sort_order']])).toEqual([
      ['folder-pull', 0],
      ['folder-empty', 1],
    ]);
    const routines = batch.routines ?? [];
    expect(routines.map((row) => [row.id, row.data['folder_id']])).toEqual([
      ['routine-b', 'folder-pull'],
      ['routine-a', null],
    ]);
  });

  it('reads a backup from before folders with every routine unfiled', () => {
    const old = {
      ...SAMPLE_BACKUP,
      routines: SAMPLE_BACKUP.routines.map((entry) => {
        const copy = { ...entry };
        delete copy.folderId;
        return copy;
      }),
    };
    delete old.routineFolders;
    const back = rowsToBackup(backupToBatch(old) as SyncedRows, old.exportedAt);
    expect(back.routineFolders).toEqual([]);
    expect(back.routines.every((routine) => routine.folderId === undefined)).toBe(true);
  });
});

describe('the weekly plan in a backup', () => {
  it('keeps each item with its day, kind, place in the day and details', () => {
    const rows = backupToBatch(SAMPLE_BACKUP).planned_sessions ?? [];
    expect(
      rows.map((row) => [row.id, row.data['day'], row.data['kind'], row.data['sort_order']]),
    ).toEqual([
      ['ps-1', '2026-12-07', 'strength', 0],
      ['ps-2', '2026-12-07', 'cardio', 1],
      ['ps-3', '2026-12-08', 'rest', 0],
    ]);
    expect(rows[1]?.data['edited_at']).toBe('2026-12-06T09:30:00.000Z');
    expect(rows[1]?.data['document']).toEqual(SAMPLE_BACKUP.plannedSessions?.[1]?.document);
  });

  it('reads the items back by day, then their place in the day', () => {
    const shuffled = {
      ...SAMPLE_BACKUP,
      plannedSessions: [...(SAMPLE_BACKUP.plannedSessions ?? [])].reverse(),
    };
    const back = rowsToBackup(backupToBatch(shuffled) as SyncedRows, SAMPLE_BACKUP.exportedAt);
    expect(back.plannedSessions).toEqual(SAMPLE_BACKUP.plannedSessions);
  });
});
