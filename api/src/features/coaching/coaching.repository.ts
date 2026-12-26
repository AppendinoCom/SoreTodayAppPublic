import type { Database } from '../../db/database.js';
import {
  inviteReadStore,
  inviteWriteStore,
  notificationStore,
  purgeStore,
} from './coaching.repository.invites.js';
import {
  accessStore,
  profileStore,
  relationshipFindStore,
  relationshipPatchStore,
  relationshipReadStore,
} from './coaching.repository.people.js';
import type { CoachingRepository } from './coaching.repository.types.js';

export type * from './coaching.repository.types.js';

/** All coach tables live behind the API's own role; every method is called from CoachingService. */
export function createCoachingRepository(db: Database): CoachingRepository {
  return {
    transaction: (work) => db.transaction().execute(work),
    ...profileStore(),
    ...relationshipReadStore(),
    ...relationshipFindStore(),
    ...relationshipPatchStore(),
    ...accessStore(db),
    ...inviteReadStore(),
    ...inviteWriteStore(),
    ...notificationStore(),
    ...purgeStore(),
  };
}
