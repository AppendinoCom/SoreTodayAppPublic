import type { UserScope, UserTransaction } from '../../db/user-scope.js';
import { itemsInOrder } from '../../engine/gyms/equipment-catalogue.js';
import { gymFitOf, missingEquipment } from '../../engine/library/equipment-needs.js';
import { gymItemsOf } from '../../engine/library/gym-items.js';
import type { DecodedRow } from '../../model/decode.js';
import type { RowDataOf } from '../../model/rows.js';
import { flat } from '../../model/resources.js';
import { createGymNow, type GymNow } from './active-gym.js';
import type { GymsRepository } from './gyms.repository.js';

export type GymView = RowDataOf<'gyms'> & {
  id: string;
  updated_at: string;
  /** The equipment as items of the catalogue, in its order. */
  items: string[];
};

export const gymView = (row: DecodedRow<'gyms'>): GymView => ({
  ...flat(row),
  items: itemsInOrder(row.data.equipment),
});

/** An exercise the gym lacks something for, with what. */
export interface OutOfReach {
  exercise_id: string;
  equipment: string[];
}

export interface GymsService {
  list(userId: string): Promise<GymView[]>;
  now(userId: string): Promise<GymNow>;
  /** The exercises the gym trained at now cannot offer; none without a gym. */
  outOfReach(userId: string): Promise<OutOfReach[]>;
}

export interface GymsDeps {
  scope: UserScope;
  repository: GymsRepository;
  now: () => Date;
  /** Every exercise the lifter can pick. */
  exercises: (
    trx: UserTransaction,
  ) => Promise<readonly { id: string; name: string; equipment: string[] }[]>;
}

export function createGymsService(deps: GymsDeps): GymsService {
  const { scope, repository } = deps;
  const gymNow = createGymNow(repository, deps.now);
  return {
    list: (userId) => scope(userId, async (trx) => (await repository.list(trx)).map(gymView)),
    now: (userId) => scope(userId, gymNow),
    outOfReach: (userId) =>
      scope(userId, async (trx) => {
        const { gym } = await gymNow(trx);
        if (gym === null) return [];
        const items = gymItemsOf(gym.equipment);
        return (await deps.exercises(trx))
          .filter((exercise) => gymFitOf(exercise, items) === 'missing')
          .map((exercise) => ({
            exercise_id: exercise.id,
            equipment: missingEquipment(exercise, items),
          }));
      }),
  };
}
