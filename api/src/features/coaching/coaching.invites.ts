import { ApiError } from '../../plugins/api-error.js';
import { newInviteToken } from './coaching.codes.js';
import type { CoachingTransaction, InviteRow, InviteWithCoach } from './coaching.repository.js';
import type {
  CreateInviteInput,
  CreatedInviteView,
  InvitePreviewView,
  InviteView,
  RelationshipView,
} from './coaching.types.js';
import {
  closeOtherRequests,
  conflict,
  ensureProfile,
  inviteStatusOf,
  inviteViewOf,
  isUniqueViolation,
  isoOf,
  notify,
  personOf,
  validateInvite,
  viewById,
  type Ctx,
} from './coaching.context.js';

export function createInviteOp(
  ctx: Ctx,
  userId: string,
  input: CreateInviteInput,
): Promise<CreatedInviteView> {
  return ctx.repository.transaction(async (trx) => {
    await ensureProfile(ctx, trx, userId);
    const made = newInviteToken();
    const at = ctx.now();
    const days = input.expires_in_days ?? 14;
    const expires = new Date(at.getTime() + days * 24 * 60 * 60 * 1000);
    const row: InviteRow = {
      id: ctx.newId(),
      coach_user_id: userId,
      email: input.email?.trim().toLowerCase() || null,
      token_hash: made.hash,
      created_at: at.toISOString(),
      expires_at: expires.toISOString(),
      accepted_at: null,
      accepted_by: null,
      accepted_relationship_id: null,
      revoked_at: null,
    };
    await ctx.repository.insertInvite(trx, row);
    const base = ctx.webUrl.replace(/\/+$/, '');
    return { ...inviteViewOf(row, at), token: made.token, url: `${base}/invite/${made.token}` };
  });
}

export function listInvitesOp(ctx: Ctx, userId: string): Promise<InviteView[]> {
  return ctx.repository.transaction(async (trx) => {
    const at = ctx.now();
    return (await ctx.repository.invitesByCoach(trx, userId)).map((invite) =>
      inviteViewOf(invite, at),
    );
  });
}

export function revokeInviteOp(ctx: Ctx, userId: string, inviteId: string): Promise<void> {
  return ctx.repository.transaction(async (trx) => {
    const invite = await ctx.repository.inviteWithCoach(trx, inviteId);
    if (invite === null || invite.coach_user_id !== userId)
      throw new ApiError(404, 'not_found', 'No such invite');
    if (inviteStatusOf(invite, ctx.now()) !== 'pending')
      throw conflict('invite_not_pending', 'Only a pending invite can be revoked');
    await ctx.repository.updateInvite(trx, inviteId, { revoked_at: isoOf(ctx) });
  });
}

export function previewInviteOp(
  ctx: Ctx,
  userId: string,
  token: string,
): Promise<InvitePreviewView> {
  return ctx.repository.transaction(async (trx) => {
    const invite = await validateInvite(ctx, trx, token, false);
    if (invite.coach_user_id === userId)
      throw new ApiError(400, 'own_invite', 'This is your own invite link');
    if (invite.accepted_at !== null)
      throw conflict('invite_used', 'This invite link was already used');
    const active = await ctx.repository.activeLinkForClient(trx, userId);
    if (active !== null && active.coach_user_id !== invite.coach_user_id)
      throw conflict('client_already_managed', 'You already have a coach');
    return {
      id: invite.id,
      email: invite.email,
      expires_at: invite.expires_at,
      coach: personOf({
        user_id: invite.coach_user_id,
        member_id: invite.coach_member_id,
        display_name: invite.coach_display_name,
      }),
      already_connected: active !== null && active.coach_user_id === invite.coach_user_id,
    };
  });
}

async function existingInviteResult(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  invite: InviteWithCoach,
): Promise<{ relationship: RelationshipView; already_connected: boolean }> {
  if (invite.accepted_by === userId && invite.accepted_relationship_id !== null) {
    const existing = await ctx.repository.relationship(trx, invite.accepted_relationship_id);
    if (existing !== null && existing.status === 'active')
      return {
        relationship: await viewById(ctx, trx, existing.id),
        already_connected: true,
      };
  }
  throw conflict('invite_used', 'This invite link was already used');
}

async function assertCanAcceptInvite(
  ctx: Ctx,
  trx: CoachingTransaction,
  userId: string,
  invite: InviteWithCoach,
): Promise<void> {
  if (invite.coach_user_id === userId)
    throw new ApiError(400, 'own_invite', 'This is your own invite link');
  if ((await ctx.repository.activeLinkForClient(trx, userId, true)) !== null)
    throw conflict('client_already_managed', 'You already have a coach');
  const links = await ctx.repository.openLinksBetween(trx, userId, invite.coach_user_id);
  if (
    links.some(
      (link) => link.coach_user_id === userId && link.client_user_id === invite.coach_user_id,
    )
  )
    throw conflict('coaching_cycle', 'You already coach this person');
}

export function acceptInviteOp(
  ctx: Ctx,
  userId: string,
  token: string,
): Promise<{ relationship: RelationshipView; already_connected: boolean }> {
  return ctx.repository
    .transaction(async (trx) => {
      const invite = await validateInvite(ctx, trx, token, true);
      if (invite.accepted_at !== null) return existingInviteResult(ctx, trx, userId, invite);
      await assertCanAcceptInvite(ctx, trx, userId, invite);
      const client = await ensureProfile(ctx, trx, userId);
      await ensureProfile(ctx, trx, invite.coach_user_id);
      const at = isoOf(ctx);
      const created = await ctx.repository.insertRelationship(trx, {
        id: ctx.newId(),
        coach_user_id: invite.coach_user_id,
        client_user_id: userId,
        status: 'active',
        initiated_by: 'invite',
        created_at: at,
        accepted_at: at,
        ended_at: null,
        ended_by: null,
      });
      await ctx.repository.updateInvite(trx, invite.id, {
        accepted_at: at,
        accepted_by: userId,
        accepted_relationship_id: created.id,
      });
      await closeOtherRequests(ctx, trx, userId, created.id, at, client);
      await notify(
        ctx,
        trx,
        invite.coach_user_id,
        'client_joined',
        {
          relationship_id: created.id,
          client_user_id: userId,
          client_member_id: client.member_id,
          client_display_name: client.display_name,
          invite_id: invite.id,
        },
        at,
      );
      return { relationship: await viewById(ctx, trx, created.id), already_connected: false };
    })
    .catch((error: unknown) => {
      if (isUniqueViolation(error))
        throw conflict('client_already_managed', 'You already have a coach');
      throw error;
    });
}
