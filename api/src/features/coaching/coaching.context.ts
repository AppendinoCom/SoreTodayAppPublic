import { ApiError } from '../../plugins/api-error.js';
import { hashInviteToken, newMemberCode } from './coaching.codes.js';
import type {
  CoachingTransaction,
  InviteRow,
  InviteWithCoach,
  MemberProfileRow,
  NotificationKind,
  RelationshipWithProfiles,
} from './coaching.repository.js';
import type {
  CoachProfileView,
  CoachingDeps,
  InviteStatus,
  InviteView,
  PersonView,
  RelationshipView,
} from './coaching.types.js';

export type Ctx = CoachingDeps;

export const isoOf = (ctx: Ctx): string => ctx.now().toISOString();

export const personOf = (row: {
  user_id: string;
  member_id: string;
  display_name: string | null;
}): PersonView => ({
  user_id: row.user_id,
  member_id: row.member_id,
  display_name: row.display_name,
});

export const relationshipOf = (row: RelationshipWithProfiles): RelationshipView => ({
  id: row.id,
  status: row.status,
  initiated_by: row.initiated_by,
  created_at: row.created_at,
  accepted_at: row.accepted_at,
  ended_at: row.ended_at,
  coach: personOf({
    user_id: row.coach_user_id,
    member_id: row.coach_member_id,
    display_name: row.coach_display_name,
  }),
  client: personOf({
    user_id: row.client_user_id,
    member_id: row.client_member_id,
    display_name: row.client_display_name,
  }),
});

export const inviteStatusOf = (invite: InviteRow, at: Date): InviteStatus => {
  if (invite.accepted_at !== null) return 'accepted';
  if (invite.revoked_at !== null) return 'revoked';
  if (Date.parse(invite.expires_at) <= at.getTime()) return 'expired';
  return 'pending';
};

export const inviteViewOf = (invite: InviteRow, at: Date): InviteView => ({
  id: invite.id,
  email: invite.email,
  status: inviteStatusOf(invite, at),
  created_at: invite.created_at,
  expires_at: invite.expires_at,
  accepted_at: invite.accepted_at,
  revoked_at: invite.revoked_at,
  relationship_id: invite.accepted_relationship_id,
});

export function conflict(code: string, message: string): ApiError {
  return new ApiError(409, code, message);
}

export function isUniqueViolation(error: unknown): boolean {
  return (
    typeof error === 'object' && error !== null && (error as { code?: unknown }).code === '23505'
  );
}

export async function ensureProfile(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
): Promise<MemberProfileRow> {
  const existing = await ctx.repository.profileByUser(trx, userId);
  if (existing !== null) return existing;
  const at = isoOf(ctx);
  for (let attempt = 0; attempt < 8; attempt++) {
    const inserted = await ctx.repository.insertProfile(trx, {
      user_id: userId,
      member_id: newMemberCode(),
      display_name: null,
      created_at: at,
      updated_at: at,
    });
    if (inserted !== null) return inserted;
    const raced = await ctx.repository.profileByUser(trx, userId);
    if (raced !== null) return raced;
  }
  throw new Error('Could not allocate a member id');
}

export async function notify(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  kind: NotificationKind,
  payload: Record<string, unknown>,
  at: string,
): Promise<void> {
  await ctx.repository.insertNotification(trx, {
    id: ctx.newId(),
    user_id: userId,
    kind,
    payload,
    created_at: at,
  });
}

export async function closeOtherRequests(
  ctx: Ctx,
  trx: CoachingTransaction,
  clientId: string,
  exceptId: string,
  at: string,
  client: MemberProfileRow,
): Promise<void> {
  const pending = await ctx.repository.pendingLinksForClient(trx, clientId, exceptId);
  for (const link of pending) {
    await ctx.repository.updateRelationship(trx, link.id, {
      status: 'declined',
      ended_at: at,
      ended_by: clientId,
    });
    await notify(
      ctx,
      trx,
      link.coach_user_id,
      'request_declined',
      {
        relationship_id: link.id,
        client_user_id: clientId,
        client_member_id: client.member_id,
        client_display_name: client.display_name,
      },
      at,
    );
  }
}

/** Whether the lifter switched coach mode on; read in its own transaction, before the profile's. */
export function coachModeOf(ctx: Ctx, userId: string): Promise<boolean> {
  return ctx.coachModeSetting ? ctx.coachModeSetting(userId) : Promise.resolve(false);
}

/** `setting` comes from {@link coachModeOf}, read before `trx` opened: one connection at a time. */
export async function profileView(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  setting = false,
): Promise<CoachProfileView> {
  const profile = await ensureProfile(ctx, trx, userId);
  const active = await ctx.repository.relationshipsWithProfiles(trx, userId, {
    role: 'client',
    status: 'active',
  });
  const link = active[0];
  const clients = (
    await ctx.repository.relationshipsWithProfiles(trx, userId, { role: 'coach', status: 'active' })
  ).length;
  return {
    user_id: profile.user_id,
    member_id: profile.member_id,
    display_name: profile.display_name,
    clients,
    coach_mode: setting || clients > 0,
    coach:
      link === undefined
        ? null
        : {
            relationship_id: link.id,
            since: link.accepted_at ?? link.created_at,
            ...personOf({
              user_id: link.coach_user_id,
              member_id: link.coach_member_id,
              display_name: link.coach_display_name,
            }),
          },
  };
}

export async function viewById(
  ctx: Ctx,
  trx: CoachingTransaction,
  id: string,
): Promise<RelationshipView> {
  const row = await ctx.repository.relationshipWithProfiles(trx, id);
  if (row === null) throw new ApiError(404, 'not_found', 'No such coaching link');
  return relationshipOf(row);
}

export async function validateInvite(
  ctx: Ctx,
  trx: CoachingTransaction,
  token: string,
  lock: boolean,
): Promise<InviteWithCoach> {
  const invite = await ctx.repository.inviteByHash(trx, hashInviteToken(token), lock);
  if (invite === null) throw new ApiError(404, 'invite_not_found', 'No such invite link');
  if (invite.revoked_at !== null)
    throw new ApiError(410, 'invite_revoked', 'This invite link was revoked');
  if (Date.parse(invite.expires_at) <= ctx.now().getTime())
    throw new ApiError(410, 'invite_expired', 'This invite link has expired');
  return invite;
}
