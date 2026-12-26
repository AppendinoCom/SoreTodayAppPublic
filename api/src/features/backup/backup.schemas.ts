import { z } from 'zod';
import { BACKUP_FORMAT, BACKUP_VERSION } from '../../engine/backup/backup-format.js';
import { instant } from '../../model/primitives.js';

/**
 * The backup file the app writes (`docs/SYNC_AND_API.md`): the frame is checked strictly enough
 * that a damaged file fails as validation instead of half-importing; unknown keys are kept.
 */
export const backupInput = z
  .looseObject({
    format: z.literal(BACKUP_FORMAT),
    version: z.number().int().min(1).max(BACKUP_VERSION),
    exportedAt: instant,
    settings: z.record(z.string(), z.json()).default({}),
    exercises: z.array(z.looseObject({ id: z.string().min(1), name: z.string().min(1) })),
    programs: z.array(
      z.looseObject({
        program: z.looseObject({ id: z.string().min(1), name: z.string().min(1) }),
      }),
    ),
    routines: z.array(
      z.looseObject({
        routine: z.looseObject({ id: z.string().min(1), name: z.string().min(1) }),
        createdAt: z.string().min(1),
        updatedAt: z.string().min(1),
      }),
    ),
    routineFolders: z
      .array(z.looseObject({ id: z.string().min(1), name: z.string().min(1) }))
      .optional(),
    workouts: z.array(
      z.looseObject({
        id: z.string().min(1),
        startedAt: z.string().min(1),
        exercises: z.array(
          z.looseObject({
            exercise: z.string().min(1),
            sets: z.array(z.looseObject({ index: z.number().int(), at: z.string().min(1) })),
          }),
        ),
      }),
    ),
    notes: z.array(
      z.looseObject({
        exercise: z.string().min(1),
        text: z.string(),
        createdAt: z.string().min(1),
      }),
    ),
    progressResets: z.record(z.string(), z.string()),
    gyms: z.array(
      z.looseObject({
        id: z.string().min(1),
        name: z.string().min(1),
        equipment: z.array(z.string()),
      }),
    ),
    weekPlan: z.record(z.string(), z.string()).optional(),
    dayMoves: z
      .array(z.looseObject({ from: z.string(), to: z.string(), movedAt: z.string() }))
      .optional(),
    weighIns: z
      .array(z.looseObject({ id: z.string(), day: z.string(), kg: z.number() }))
      .optional(),
    bodyMeasurements: z
      .array(
        z.looseObject({ id: z.string(), day: z.string(), kind: z.string(), value: z.number() }),
      )
      .optional(),
    plannedSessions: z
      .array(
        z.looseObject({
          id: z.string().min(1),
          day: z.string().min(1),
          kind: z.string().min(1),
          order: z.number().int(),
          document: z.record(z.string(), z.json()),
          createdAt: z.string().min(1),
          updatedAt: z.string().min(1),
        }),
      )
      .optional(),
    wellnessDays: z.array(z.looseObject({ day: z.string().min(1) })).optional(),
    wellnessCheckIns: z.array(z.looseObject({ day: z.string().min(1) })).optional(),
  })
  .meta({ id: 'AppBackupFile' });

export const backupImportResult = z
  .object({
    imported_rows: z.number().int().min(0),
    unchanged_rows: z.number().int().min(0),
  })
  .meta({ id: 'BackupImport' });
