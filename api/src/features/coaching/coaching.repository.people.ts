import type { Database } from '../../db/database.js';
import type { CoachingRepository, RelationshipPatch } from './coaching.repository.types.js';
import {
  applyRelationshipFilter,
  asProfile,
  asRelationship,
  asRelationshipWithProfiles,
  profileColumns,
  profilesQuery,
  relationshipColumns,
  relationshipProfileSelection,
} from './coaching.repository.shared.js';

export function profileStore(): Pick<
  CoachingRepository,
  'profileByUser' | 'profileByMemberId' | 'insertProfile' | 'updateDisplayName'
> {
  return {
    async profileByUser(trx, userId) {
      const row = await trx
        .selectFrom('member_profiles')
        .select(profileColumns)
        .where('user_id', '=', userId)
        .executeTakeFirst();
      return row === undefined ? null : asProfile(row);
    },
    async profileByMemberId(trx, memberId) {
      const row = await trx
        .selectFrom('member_profiles')
        .select(profileColumns)
        .where('member_id', '=', memberId)
        .executeTakeFirst();
      return row === undefined ? null : asProfile(row);
    },
    async insertProfile(trx, row) {
      const inserted = await trx
        .insertInto('member_profiles')
        .values(row)
        .onConflict((conflict) => conflict.doNothing())
        .returning(profileColumns)
        .executeTakeFirst();
      return inserted === undefined ? null : asProfile(inserted);
    },
    async updateDisplayName(trx, userId, displayName, at) {
      const updated = await trx
        .updateTable('member_profiles')
        .set({ display_name: displayName, updated_at: at })
        .where('user_id', '=', userId)
        .returning(profileColumns)
        .executeTakeFirst();
      return updated === undefined ? null : asProfile(updated);
    },
  };
}

export function relationshipReadStore(): Pick<
  CoachingRepository,
  | 'relationship'
  | 'relationshipWithProfiles'
  | 'relationshipsWithProfiles'
  | 'pendingLinksForClient'
> {
  return {
    async relationship(trx, id, lock = false) {
      let query = trx
        .selectFrom('coaching_relationships')
        .select(relationshipColumns)
        .where('id', '=', id);
      if (lock) query = query.forUpdate();
      const row = await query.executeTakeFirst();
      return row === undefined ? null : asRelationship(row);
    },
    async relationshipWithProfiles(trx, id) {
      const row = await profilesQuery(trx)
        .select(relationshipProfileSelection)
        .where('r.id', '=', id)
        .executeTakeFirst();
      return row === undefined ? null : asRelationshipWithProfiles(row);
    },
    async relationshipsWithProfiles(trx, userId, filter = {}) {
      const query = applyRelationshipFilter(profilesQuery(trx), userId, filter);
      const rows = await query
        .select(relationshipProfileSelection)
        .orderBy('r.created_at', 'desc')
        .execute();
      return rows.map(asRelationshipWithProfiles);
    },
    async pendingLinksForClient(trx, clientId, exceptId) {
      const rows = await trx
        .selectFrom('coaching_relationships')
        .select(relationshipColumns)
        .where('client_user_id', '=', clientId)
        .where('status', '=', 'pending')
        .where('id', '<>', exceptId)
        .execute();
      return rows.map(asRelationship);
    },
  };
}

export function relationshipFindStore(): Pick<
  CoachingRepository,
  'openLinksBetween' | 'activeLinkForClient' | 'insertRelationship'
> {
  return {
    async openLinksBetween(trx, first, second) {
      const rows = await trx
        .selectFrom('coaching_relationships')
        .select(relationshipColumns)
        .where((eb) =>
          eb.or([
            eb.and([
              eb('coach_user_id', '=', first),
              eb('client_user_id', '=', second),
              eb('status', 'in', ['pending', 'active']),
            ]),
            eb.and([
              eb('coach_user_id', '=', second),
              eb('client_user_id', '=', first),
              eb('status', 'in', ['pending', 'active']),
            ]),
          ]),
        )
        .execute();
      return rows.map(asRelationship);
    },
    async activeLinkForClient(trx, clientId, lock = false) {
      let query = trx
        .selectFrom('coaching_relationships')
        .select(relationshipColumns)
        .where('client_user_id', '=', clientId)
        .where('status', '=', 'active');
      if (lock) query = query.forUpdate();
      const row = await query.executeTakeFirst();
      return row === undefined ? null : asRelationship(row);
    },
    async insertRelationship(trx, row) {
      const inserted = await trx
        .insertInto('coaching_relationships')
        .values(row)
        .returning(relationshipColumns)
        .executeTakeFirstOrThrow();
      return asRelationship(inserted);
    },
  };
}

export function relationshipPatchStore(): Pick<CoachingRepository, 'updateRelationship'> {
  return {
    async updateRelationship(trx, id, patch) {
      if (
        patch.status === undefined &&
        patch.accepted_at === undefined &&
        patch.ended_at === undefined &&
        patch.ended_by === undefined
      )
        return;
      const update: RelationshipPatch = {};
      if (patch.status !== undefined) update.status = patch.status;
      if (patch.accepted_at !== undefined) update.accepted_at = patch.accepted_at;
      if (patch.ended_at !== undefined) update.ended_at = patch.ended_at;
      if (patch.ended_by !== undefined) update.ended_by = patch.ended_by;
      await trx.updateTable('coaching_relationships').set(update).where('id', '=', id).execute();
    },
  };
}

export function accessStore(
  db: Database,
): Pick<CoachingRepository, 'hasActiveLink' | 'isClientManaged'> {
  return {
    async hasActiveLink(coachId, clientId) {
      const row = await db
        .selectFrom('coaching_relationships')
        .select('id')
        .where('coach_user_id', '=', coachId)
        .where('client_user_id', '=', clientId)
        .where('status', '=', 'active')
        .executeTakeFirst();
      return row !== undefined;
    },
    async isClientManaged(clientId) {
      const row = await db
        .selectFrom('coaching_relationships')
        .select('id')
        .where('client_user_id', '=', clientId)
        .where('status', '=', 'active')
        .executeTakeFirst();
      return row !== undefined;
    },
  };
}
