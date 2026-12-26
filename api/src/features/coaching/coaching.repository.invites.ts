import { sql } from 'kysely';
import type { CoachingRepository, InvitePatch } from './coaching.repository.types.js';
import {
  asInvite,
  asInviteWithCoach,
  asNotification,
  inviteColumns,
  inviteSelection,
  notificationColumns,
} from './coaching.repository.shared.js';

export function inviteReadStore(): Pick<
  CoachingRepository,
  'inviteByHash' | 'inviteWithCoach' | 'invitesByCoach'
> {
  return {
    async inviteByHash(trx, hash, lock = false) {
      let query = trx
        .selectFrom('coach_invites as i')
        .innerJoin('member_profiles as cp', 'cp.user_id', 'i.coach_user_id')
        .select(inviteSelection)
        .where('i.token_hash', '=', hash);
      if (lock) query = query.forUpdate('i');
      const row = await query.executeTakeFirst();
      return row === undefined ? null : asInviteWithCoach(row);
    },
    async inviteWithCoach(trx, id) {
      const row = await trx
        .selectFrom('coach_invites as i')
        .innerJoin('member_profiles as cp', 'cp.user_id', 'i.coach_user_id')
        .select(inviteSelection)
        .where('i.id', '=', id)
        .executeTakeFirst();
      return row === undefined ? null : asInviteWithCoach(row);
    },
    async invitesByCoach(trx, coachId) {
      const rows = await trx
        .selectFrom('coach_invites')
        .select(inviteColumns)
        .where('coach_user_id', '=', coachId)
        .orderBy('created_at', 'desc')
        .execute();
      return rows.map(asInvite);
    },
  };
}

export function inviteWriteStore(): Pick<CoachingRepository, 'insertInvite' | 'updateInvite'> {
  return {
    async insertInvite(trx, row) {
      await trx.insertInto('coach_invites').values(row).execute();
    },
    async updateInvite(trx, id, patch) {
      if (
        patch.accepted_at === undefined &&
        patch.accepted_by === undefined &&
        patch.accepted_relationship_id === undefined &&
        patch.revoked_at === undefined
      )
        return;
      const update: InvitePatch = {};
      if (patch.accepted_at !== undefined) update.accepted_at = patch.accepted_at;
      if (patch.accepted_by !== undefined) update.accepted_by = patch.accepted_by;
      if (patch.accepted_relationship_id !== undefined)
        update.accepted_relationship_id = patch.accepted_relationship_id;
      if (patch.revoked_at !== undefined) update.revoked_at = patch.revoked_at;
      await trx.updateTable('coach_invites').set(update).where('id', '=', id).execute();
    },
  };
}

export function notificationStore(): Pick<
  CoachingRepository,
  'insertNotification' | 'notifications' | 'unreadNotificationCount' | 'markNotificationsRead'
> {
  return {
    async insertNotification(trx, row) {
      await trx
        .insertInto('coach_notifications')
        .values({
          id: row.id,
          user_id: row.user_id,
          kind: row.kind,
          payload: JSON.stringify(row.payload),
          created_at: row.created_at,
          dedupe_key: row.dedupe_key ?? null,
        })
        .onConflict((conflict) =>
          conflict
            .columns(['user_id', 'dedupe_key'])
            .where('dedupe_key', 'is not', null)
            .doNothing(),
        )
        .execute();
    },
    async notifications(trx, userId, { limit, unreadOnly }) {
      let query = trx
        .selectFrom('coach_notifications')
        .select(notificationColumns)
        .where('user_id', '=', userId)
        .orderBy('created_at', 'desc')
        .orderBy('id', 'desc')
        .limit(limit);
      if (unreadOnly) query = query.where('read_at', 'is', null);
      const rows = await query.execute();
      return rows.map(asNotification);
    },
    async unreadNotificationCount(trx, userId) {
      const row = await trx
        .selectFrom('coach_notifications')
        .select((eb) => eb.fn.countAll<string>().as('count'))
        .where('user_id', '=', userId)
        .where('read_at', 'is', null)
        .executeTakeFirst();
      return Number(row?.count ?? 0);
    },
    async markNotificationsRead(trx, userId, ids, at) {
      if (ids !== undefined && ids.length === 0) return;
      let query = trx
        .updateTable('coach_notifications')
        .set({ read_at: at })
        .where('user_id', '=', userId)
        .where('read_at', 'is', null);
      if (ids !== undefined) query = query.where('id', 'in', [...ids]);
      await query.execute();
    },
  };
}

/** The tables with rows between people, which `purgeUser` clears of one of them. */
export const COACHING_TABLES = [
  'coach_client_notes',
  'coach_notifications',
  'coaching_relationships',
  'coach_invites',
  'member_profiles',
] as const;

export function purgeStore(): Pick<CoachingRepository, 'purgeUser'> {
  return {
    async purgeUser(trx, userId) {
      let count = 0;
      const run = async (query: ReturnType<typeof sql>) => {
        const result = await query.execute(trx);
        count += Number(result.numAffectedRows ?? 0);
      };
      await run(sql`delete from app.coach_client_notes
        where coach_user_id = ${userId} or client_user_id = ${userId}`);
      await run(sql`delete from app.coach_notifications
        where user_id = ${userId}
          or payload->>'client_user_id' = ${userId}
          or payload->>'coach_user_id' = ${userId}
          or payload->>'user_id' = ${userId}`);
      await run(sql`delete from app.coaching_relationships
        where coach_user_id = ${userId} or client_user_id = ${userId}`);
      await run(sql`update app.coach_invites set accepted_by = null where accepted_by = ${userId}`);
      await run(sql`delete from app.coach_invites where coach_user_id = ${userId}`);
      await run(sql`delete from app.member_profiles where user_id = ${userId}`);
      return count;
    },
  };
}
