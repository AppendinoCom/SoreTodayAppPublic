import { z } from 'zod';

const count = z.number().int().min(0);

export const historyDeletion = z
  .object({
    deleted_workouts: count,
    deleted_baselines: count.describe('Progress baselines (`progress_resets`) that went with them'),
  })
  .meta({ id: 'HistoryDeletion' });
export type HistoryDeletion = z.output<typeof historyDeletion>;

export const wellnessDeletion = z
  .object({ deleted_days: count, deleted_check_ins: count })
  .meta({ id: 'WellnessDeletion' });
export type WellnessDeletion = z.output<typeof wellnessDeletion>;

export const dataDeletion = z
  .object({
    deleted_rows: count.describe('Rows deleted, without what hangs under them'),
    kept_coach_plan: z
      .boolean()
      .describe(
        'A coach manages the plan: the programs, routines, planned days and exercises stay',
      ),
  })
  .meta({ id: 'DataDeletion' });
export type DataDeletion = z.output<typeof dataDeletion>;
