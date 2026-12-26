import { z } from 'zod';
import { rowId } from '../../model/primitives.js';

export const planSummary = z
  .object({
    days: z.number().int().describe('Program days, or routines'),
    days_per_week: z
      .object({ fewest: z.number().int(), most: z.number().int() })
      .nullish()
      .describe(
        'Training days a week of a program; null for routines, left out of a snapshot from before it',
      ),
    weeks: z.number().int().describe('Program weeks; 0 for routines'),
    exercises: z.number().int().describe('Different exercises the days name'),
    muscles: z.array(z.string()).describe('Muscles most slots train first, most first; at most 4'),
  })
  .meta({ id: 'PlanSummary' });

export const planFileDocument = z
  .object({
    format: z.literal('soretoday.plan'),
    kind: z.enum(['routines', 'program']),
    version: z.number().int(),
    exportedAt: z.string(),
    name: z.string().optional(),
    exercises: z.array(z.unknown()).describe("The app's exercise JSON: id, name, muscles, …"),
    routines: z
      .array(z.unknown())
      .optional()
      .describe('`{routine, createdAt, updatedAt, folderId?}` as in a backup'),
    routineFolders: z.array(z.unknown()).optional().describe('`{id, name}`'),
    programs: z.array(z.unknown()).optional().describe('`{program}`: the program document'),
  })
  .describe(
    "A plan file as the app writes it (app/lib/domain/export/plan_file.dart): routines or one program in a backup's shapes, with the exercises they use that are not in the library",
  )
  .meta({ id: 'PlanFile' });

const kind = z.enum(['program', 'routines']);

export const shareResource = z
  .object({
    id: z.uuid(),
    slug: z.string().describe('The public part of the link'),
    url: z.string().describe('The public page of the share, for the link and its QR code'),
    kind,
    source: z.object({
      program_id: z.string().nullable(),
      routine_ids: z.array(z.string()),
      folder_id: z.string().nullable(),
    }),
    name: z.string(),
    author_name: z.string().nullable().describe('Shown as author; null shows none'),
    listed: z.boolean().describe('In the public library; otherwise only the link finds it'),
    summary: planSummary,
    created_at: z.string(),
    updated_at: z.string().describe('When the snapshot was last taken'),
  })
  .meta({ id: 'Share' });

const name = z.string().trim().min(1).max(200);
const authorName = z
  .string()
  .max(80)
  .nullable()
  .describe('The name shown as author; empty or null shows none');

export const newShareBody = z
  .object({
    source: z
      .object({
        program_id: rowId.optional(),
        routine_ids: z.array(rowId).min(1).max(100).optional(),
        folder_id: rowId.optional(),
      })
      .describe('Exactly one: a program, some routines in the given set, or a whole folder'),
    name: name.optional().describe("By default the program's, the folder's or the routine's name"),
    author_name: authorName
      .optional()
      .describe("The name shown as author; empty or null shows none, left out the lifter's name"),
    listed: z.boolean().default(false),
  })
  .meta({ id: 'NewShare' });

export const shareChangeBody = z
  .object({
    name: name.optional(),
    author_name: authorName.optional(),
    listed: z.boolean().optional(),
  })
  .meta({ id: 'ShareChange' });

export const publicExercise = z
  .object({
    name: z.string(),
    primary_muscles: z.array(z.string()),
    secondary_muscles: z.array(z.string()),
    equipment: z.array(z.string()),
  })
  .meta({ id: 'PublicExercise' });

export const publicShareSummary = z
  .object({
    slug: z.string(),
    url: z.string(),
    kind,
    name: z.string(),
    author_name: z.string().nullable(),
    listed: z.boolean(),
    summary: planSummary,
    created_at: z.string(),
    updated_at: z.string(),
  })
  .meta({ id: 'PublicShareSummary' });

export const publicShare = publicShareSummary
  .extend({
    plan: planFileDocument,
    exercises: z
      .record(z.string(), publicExercise)
      .describe('Every exercise the plan names, by id: from the plan or the server library'),
  })
  .meta({ id: 'PublicShare' });

export const planImportBody = z
  .object({
    share: z.string().optional().describe('The slug of a share to copy'),
    plan: z.record(z.string(), z.unknown()).optional().describe('A plan file to copy'),
    legacy: z
      .record(z.string(), z.unknown())
      .optional()
      .describe(
        'A program JSON of SoreToday v2 (`program_name`, `weeks`), always added as a new one',
      ),
  })
  .describe('Exactly one of `share`, `plan` and `legacy`')
  .meta({ id: 'PlanImport' });

export const planImportResult = z
  .object({
    programs: z.number().int(),
    routines: z.number().int(),
    folders: z.number().int(),
    exercises: z.number().int().describe('Exercises added; ones the account had stay as they are'),
    program_ids: z.array(z.string()),
    routine_ids: z.array(z.string()),
    folder_ids: z.array(z.string()),
    warnings: z
      .array(z.string())
      .describe('What of a v2 program could not be carried over one to one, in English'),
  })
  .meta({ id: 'PlanImportResult' });
