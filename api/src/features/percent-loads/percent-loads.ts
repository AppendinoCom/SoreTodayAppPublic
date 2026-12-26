import type { PlanLoadsReader } from '../../db/plan-loads.js';
import type { UserTransaction } from '../../db/user-scope.js';
import type { GymHere, LoadedExercise } from '../../engine/loads/gym-loads.js';
import { plannedGrid, recentMax } from '../../engine/loads/percent-load.js';
import { planLoadOf, plannedPercents } from '../../engine/loads/plan-loads.js';
import { tipSettingsOf } from '../../engine/tips/tip-settings.js';
import type { PercentLoadsRepository } from './percent-loads.repository.js';

export interface PercentLoadsDeps {
  repository: PercentLoadsRepository;
  /** Names and equipment, the lifter's own over the library's. */
  exercises(trx: UserTransaction, ids: readonly string[]): Promise<Map<string, LoadedExercise>>;
  /** The gym the lifter trains at now; null without one. */
  activeGym(trx: UserTransaction): Promise<GymHere | null>;
  now(): Date;
}

/** Tells what planned percentages come to by the lifter's log, gym and settings, as the app does. */
export function createPlanLoadsReader(deps: PercentLoadsDeps): PlanLoadsReader {
  const { repository } = deps;
  return async (trx, plans) => {
    const planned = plans.map(plannedPercents);
    const all = planned.flat();
    if (all.length === 0) return plans.map(() => null);
    const maxIds = [...new Set(all.map(({ maxOf }) => maxOf))];
    const sessions = await repository.sessions(trx, maxIds);
    const resets = await repository.resets(trx, maxIds);
    const settings = tipSettingsOf(await repository.settings(trx));
    const gym = await deps.activeGym(trx);
    const exercises = await deps.exercises(trx, [...new Set(all.map((each) => each.exerciseId))]);
    const now = deps.now();
    const maxOf = (id: string) => recentMax(sessions.get(id) ?? [], resets.get(id) ?? null, now);
    return planned.map((percents) =>
      percents.length === 0
        ? null
        : percents.map((each) =>
            planLoadOf(each, maxOf(each.maxOf), exercises.get(each.exerciseId), (exercise) =>
              plannedGrid(exercise, gym, settings),
            ),
          ),
    );
  };
}
