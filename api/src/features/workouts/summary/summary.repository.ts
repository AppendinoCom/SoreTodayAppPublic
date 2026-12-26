import type { UserTransaction } from '../../../db/user-scope.js';
import type { DecodedRow } from '../../../model/decode.js';

/** The id of the last finished workout before `workout` of the same day or routine; null without. */
export async function previousAlike(
  trx: UserTransaction,
  { id, data }: DecodedRow<'workouts'>,
): Promise<string | null> {
  const { program_id, day_id, routine_id, started_at } = data;
  const earlier = trx
    .selectFrom('workouts')
    .select('id')
    .where('deleted_at', 'is', null)
    .where('completed_at', 'is not', null)
    .where('started_at', '<', started_at)
    .where('id', '!=', id)
    .orderBy('started_at', 'desc')
    .orderBy('id', 'desc');
  if (program_id !== null && day_id !== null)
    return (
      (
        await earlier
          .where('program_id', '=', program_id)
          .where('day_id', '=', day_id)
          .executeTakeFirst()
      )?.id ?? null
    );
  if (program_id !== null || routine_id === null) return null;
  const last = await earlier
    .where('program_id', 'is', null)
    .where('routine_id', '=', routine_id)
    .executeTakeFirst();
  return last?.id ?? null;
}
