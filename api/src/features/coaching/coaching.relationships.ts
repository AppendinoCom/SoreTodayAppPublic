import { ApiError } from '../../plugins/api-error.js';
import { normalizeMemberCode } from './coaching.codes.js';
import type {
  CoachingTransaction,
  NotificationKind,
  RelationshipFilter,
  RelationshipStatus,
} from './coaching.repository.js';
import type { CoachProfileView, RelationshipView } from './coaching.types.js';
import {
  closeOtherRequests,
  conflict,
  ensureProfile,
  isUniqueViolation,
  isoOf,
  notify,
  coachModeOf,
  profileView,
  relationshipOf,
  viewById,
  type Ctx,
} from './coaching.context.js';

export async function declinePending(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  relationshipId: string,
): Promise<RelationshipView> {
  const row = await ctx.repository.relationship(trx, relationshipId, true);
  if (row === null || row.client_user_id !== userId)
    throw new ApiError(404, 'not_found', 'No such coaching request');
  if (row.status !== 'pending')
    throw conflict('request_not_pending', 'This coaching request is no longer pending');
  const at = isoOf(ctx);
  await ctx.repository.updateRelationship(trx, row.id, {
    status: 'declined',
    ended_at: at,
    ended_by: userId,
  });
  const client = await ensureProfile(ctx, trx, userId);
  await notify(
    ctx,
    trx,
    row.coach_user_id,
    'request_declined',
    {
      relationship_id: row.id,
      client_user_id: userId,
      client_member_id: client.member_id,
      client_display_name: client.display_name,
    },
    at,
  );
  return viewById(ctx, trx, row.id);
}

export async function acceptPending(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  relationshipId: string,
): Promise<RelationshipView> {
  const row = await ctx.repository.relationship(trx, relationshipId, true);
  if (row === null || row.client_user_id !== userId)
    throw new ApiError(404, 'not_found', 'No such coaching request');
  if (row.status !== 'pending')
    throw conflict('request_not_pending', 'This coaching request is no longer pending');
  if ((await ctx.repository.activeLinkForClient(trx, userId, true)) !== null)
    throw conflict('client_already_managed', 'You already have a coach');
  const links = await ctx.repository.openLinksBetween(trx, userId, row.coach_user_id);
  if (
    links.some((link) => link.coach_user_id === userId && link.client_user_id === row.coach_user_id)
  )
    throw conflict('coaching_cycle', 'You already coach this person');
  const at = isoOf(ctx);
  await ctx.repository.updateRelationship(trx, row.id, { status: 'active', accepted_at: at });
  const client = await ensureProfile(ctx, trx, userId);
  await closeOtherRequests(ctx, trx, userId, row.id, at, client);
  await notify(
    ctx,
    trx,
    row.coach_user_id,
    'client_joined',
    {
      relationship_id: row.id,
      client_user_id: userId,
      client_member_id: client.member_id,
      client_display_name: client.display_name,
    },
    at,
  );
  return viewById(ctx, trx, row.id);
}

export async function updateProfileOp(
  ctx: Ctx,
  userId: string,
  input: { display_name?: string | null | undefined },
): Promise<CoachProfileView> {
  const setting = await coachModeOf(ctx, userId);
  return ctx.repository.transaction(async (trx) => {
    await ensureProfile(ctx, trx, userId);
    const name = input.display_name === undefined ? undefined : input.display_name?.trim() || null;
    if (name !== undefined) await ctx.repository.updateDisplayName(trx, userId, name, isoOf(ctx));
    return profileView(ctx, trx, userId, setting);
  });
}

export function relationshipsOp(
  ctx: Ctx,
  userId: string,
  filter: RelationshipFilter = {},
): Promise<RelationshipView[]> {
  return ctx.repository.transaction(async (trx) => {
    const rows = await ctx.repository.relationshipsWithProfiles(trx, userId, filter);
    const rank: Record<RelationshipStatus, number> = {
      active: 0,
      pending: 1,
      ended: 2,
      declined: 3,
    };
    return rows
      .sort((a, b) => rank[a.status] - rank[b.status] || b.created_at.localeCompare(a.created_at))
      .map(relationshipOf);
  });
}

async function assertCanRequest(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  targetId: string,
): Promise<void> {
  const links = await ctx.repository.openLinksBetween(trx, userId, targetId);
  if (links.some((link) => link.coach_user_id === userId && link.client_user_id === targetId))
    throw conflict('request_exists', 'A request or active link with this member exists');
  if (links.some((link) => link.coach_user_id === targetId && link.client_user_id === userId))
    throw conflict('coaching_cycle', 'This member already has a link with you');
  if ((await ctx.repository.activeLinkForClient(trx, targetId)) !== null)
    throw conflict('client_already_managed', 'This member already has a coach');
}

export function requestOp(
  ctx: Ctx,
  userId: string,
  input: { member_id: string },
): Promise<RelationshipView> {
  return ctx.repository
    .transaction(async (trx) => {
      const code = normalizeMemberCode(input.member_id);
      if (code === null) throw new ApiError(400, 'invalid_member_id', 'That is not a member id');
      const actor = await ensureProfile(ctx, trx, userId);
      const target = await ctx.repository.profileByMemberId(trx, code);
      if (target === null) throw new ApiError(404, 'member_not_found', 'No member has that id');
      if (target.user_id === userId)
        throw new ApiError(400, 'own_member_id', 'You cannot add yourself as a client');
      await assertCanRequest(ctx, trx, userId, target.user_id);
      const at = isoOf(ctx);
      const created = await ctx.repository.insertRelationship(trx, {
        id: ctx.newId(),
        coach_user_id: userId,
        client_user_id: target.user_id,
        status: 'pending',
        initiated_by: 'coach',
        created_at: at,
        accepted_at: null,
        ended_at: null,
        ended_by: null,
      });
      await notify(
        ctx,
        trx,
        target.user_id,
        'coach_request',
        {
          relationship_id: created.id,
          coach_user_id: userId,
          coach_member_id: actor.member_id,
          coach_display_name: actor.display_name,
        },
        at,
      );
      return viewById(ctx, trx, created.id);
    })
    .catch((error: unknown) => {
      if (isUniqueViolation(error))
        throw conflict('request_exists', 'A request or active link with this member exists');
      throw error;
    });
}

export function acceptOp(
  ctx: Ctx,
  userId: string,
  relationshipId: string,
): Promise<RelationshipView> {
  return ctx.repository
    .transaction((trx) => acceptPending(ctx, trx, userId, relationshipId))
    .catch((error: unknown) => {
      if (isUniqueViolation(error))
        throw conflict('client_already_managed', 'You already have a coach');
      throw error;
    });
}

export function declineOp(
  ctx: Ctx,
  userId: string,
  relationshipId: string,
): Promise<RelationshipView> {
  return ctx.repository.transaction((trx) => declinePending(ctx, trx, userId, relationshipId));
}

export function unlinkOp(ctx: Ctx, userId: string, relationshipId: string): Promise<void> {
  return ctx.repository.transaction(async (trx) => {
    const row = await ctx.repository.relationship(trx, relationshipId, true);
    if (row === null || (row.coach_user_id !== userId && row.client_user_id !== userId))
      throw new ApiError(404, 'not_found', 'No such coaching link');
    if (row.status !== 'pending' && row.status !== 'active')
      throw conflict('relationship_closed', 'This coaching link is already closed');
    const at = isoOf(ctx);
    const actorIsCoach = row.coach_user_id === userId;
    const status = !actorIsCoach && row.status === 'pending' ? 'declined' : 'ended';
    await ctx.repository.updateRelationship(trx, row.id, {
      status,
      ended_at: at,
      ended_by: userId,
    });
    const actor = await ensureProfile(ctx, trx, userId);
    const otherId = actorIsCoach ? row.client_user_id : row.coach_user_id;
    const kind: NotificationKind = actorIsCoach
      ? 'coach_ended'
      : row.status === 'pending'
        ? 'request_declined'
        : 'client_left';
    const person = actorIsCoach
      ? {
          coach_user_id: userId,
          coach_member_id: actor.member_id,
          coach_display_name: actor.display_name,
        }
      : {
          client_user_id: userId,
          client_member_id: actor.member_id,
          client_display_name: actor.display_name,
        };
    await notify(ctx, trx, otherId, kind, { relationship_id: row.id, ...person }, at);
  });
}
