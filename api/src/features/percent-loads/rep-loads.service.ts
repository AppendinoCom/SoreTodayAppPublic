import type { UserScope } from '../../db/user-scope.js';
import { loadTable, type LoadForReps } from '../../engine/loads/load-table.js';
import { plannedGrid } from '../../engine/loads/percent-load.js';
import { tipSettingsOf } from '../../engine/tips/tip-settings.js';
import type { PercentLoadsDeps } from './percent-loads.js';

export interface RepLoadsService {
  /**
   * What to load for 1 to 12 reps of an exercise at a one-rep max: weights the lifter's gym has,
   * their plates make or their step allows. Null for an exercise that is not there.
   */
  loads(userId: string, exerciseId: string, oneRepMax: number): Promise<LoadForReps[] | null>;
}

type Deps = Omit<PercentLoadsDeps, 'now'> & { scope: UserScope };

export const createRepLoadsService = ({
  scope,
  repository,
  exercises,
  activeGym,
}: Deps): RepLoadsService => ({
  loads: (userId, exerciseId, oneRepMax) =>
    scope(userId, async (trx) => {
      const exercise = (await exercises(trx, [exerciseId])).get(exerciseId);
      if (exercise === undefined) return null;
      const settings = tipSettingsOf(await repository.settings(trx));
      return loadTable(oneRepMax, plannedGrid(exercise, await activeGym(trx), settings));
    }),
});
