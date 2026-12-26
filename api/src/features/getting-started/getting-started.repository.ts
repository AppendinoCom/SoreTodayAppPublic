import type { UserTransaction } from '../../db/user-scope.js';
import { decodeRow } from '../../model/decode.js';

/** What the lifter has, as far as the first start cares. */
export interface StartFacts {
  /** A workout, a program or a routine, deleted ones too: this is no new lifter. */
  hasTrainingData: boolean;
  hasGym: boolean;
  hasRoutine: boolean;
  followsProgram: boolean;
  hasFinishedWorkout: boolean;
}

export interface GettingStartedRepository {
  facts(trx: UserTransaction): Promise<StartFacts>;
  /** The values of these settings that are set, by key. */
  settings(trx: UserTransaction, keys: readonly string[]): Promise<Map<string, unknown>>;
}

/** Row level security keeps every query to the lifter's own rows. */
export function createGettingStartedRepository(): GettingStartedRepository {
  return {
    async facts(trx) {
      const row = await trx
        .selectNoFrom((eb) => [
          eb
            .or([
              eb.exists(eb.selectFrom('workouts').select('id')),
              eb.exists(eb.selectFrom('programs').select('id')),
              eb.exists(eb.selectFrom('routines').select('id')),
            ])
            .as('data'),
          eb.exists(eb.selectFrom('gyms').select('id').where('deleted_at', 'is', null)).as('gym'),
          eb
            .exists(eb.selectFrom('routines').select('id').where('deleted_at', 'is', null))
            .as('routine'),
          eb
            .exists(
              eb
                .selectFrom('program_runs')
                .select('id')
                .where('deleted_at', 'is', null)
                .where('is_active', '=', true),
            )
            .as('run'),
          eb
            .exists(
              eb
                .selectFrom('workouts')
                .select('id')
                .where('deleted_at', 'is', null)
                .where('completed_at', 'is not', null),
            )
            .as('finished'),
        ])
        .executeTakeFirstOrThrow();
      return {
        hasTrainingData: Boolean(row.data),
        hasGym: Boolean(row.gym),
        hasRoutine: Boolean(row.routine),
        followsProgram: Boolean(row.run),
        hasFinishedWorkout: Boolean(row.finished),
      };
    },
    async settings(trx, keys) {
      const rows = await trx
        .selectFrom('settings')
        .selectAll()
        .where('id', 'in', [...keys])
        .where('deleted_at', 'is', null)
        .execute();
      return new Map(rows.map((row) => [row.id, decodeRow('settings', row).data.value]));
    },
  };
}
