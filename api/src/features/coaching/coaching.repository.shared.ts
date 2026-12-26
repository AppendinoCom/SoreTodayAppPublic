import { sql } from 'kysely';
import type {
  InviteRow,
  InviteWithCoach,
  MemberProfileRow,
  NotificationKind,
  NotificationRow,
  RelationshipFilter,
  RelationshipRow,
  RelationshipStatus,
  RelationshipWithProfiles,
} from './coaching.repository.types.js';
import type { CoachingTransaction } from './coaching.repository.types.js';

export const profileColumns = [
  'user_id',
  'member_id',
  'display_name',
  'created_at',
  'updated_at',
] as const;

export const relationshipColumns = [
  'id',
  'coach_user_id',
  'client_user_id',
  'status',
  'initiated_by',
  'created_at',
  'accepted_at',
  'ended_at',
  'ended_by',
] as const;

export const relationshipProfileSelection = [
  'r.id',
  'r.coach_user_id',
  'r.client_user_id',
  'r.status',
  'r.initiated_by',
  'r.created_at',
  'r.accepted_at',
  'r.ended_at',
  'r.ended_by',
  sql<string>`cp.member_id`.as('coach_member_id'),
  sql<string | null>`cp.display_name`.as('coach_display_name'),
  sql<string>`lp.member_id`.as('client_member_id'),
  sql<string | null>`lp.display_name`.as('client_display_name'),
] as const;

export const inviteColumns = [
  'id',
  'coach_user_id',
  'email',
  'token_hash',
  'created_at',
  'expires_at',
  'accepted_at',
  'accepted_by',
  'accepted_relationship_id',
  'revoked_at',
] as const;

export const inviteSelection = [
  'i.id',
  'i.coach_user_id',
  'i.email',
  'i.token_hash',
  'i.created_at',
  'i.expires_at',
  'i.accepted_at',
  'i.accepted_by',
  'i.accepted_relationship_id',
  'i.revoked_at',
  sql<string>`cp.member_id`.as('coach_member_id'),
  sql<string | null>`cp.display_name`.as('coach_display_name'),
] as const;

export const notificationColumns = [
  'id',
  'user_id',
  'kind',
  'payload',
  'created_at',
  'read_at',
] as const;

export const asProfile = (row: Record<string, unknown>): MemberProfileRow => ({
  user_id: String(row['user_id']),
  member_id: String(row['member_id']),
  display_name: (row['display_name'] as string | null) ?? null,
  created_at: String(row['created_at']),
  updated_at: String(row['updated_at']),
});

export const asRelationship = (row: Record<string, unknown>): RelationshipRow => ({
  id: String(row['id']),
  coach_user_id: String(row['coach_user_id']),
  client_user_id: String(row['client_user_id']),
  status: row['status'] as RelationshipStatus,
  initiated_by: row['initiated_by'] as 'coach' | 'invite',
  created_at: String(row['created_at']),
  accepted_at: (row['accepted_at'] as string | null) ?? null,
  ended_at: (row['ended_at'] as string | null) ?? null,
  ended_by: (row['ended_by'] as string | null) ?? null,
});

export const asRelationshipWithProfiles = (
  row: Record<string, unknown>,
): RelationshipWithProfiles => ({
  ...asRelationship(row),
  coach_member_id: String(row['coach_member_id']),
  coach_display_name: (row['coach_display_name'] as string | null) ?? null,
  client_member_id: String(row['client_member_id']),
  client_display_name: (row['client_display_name'] as string | null) ?? null,
});

export const asInvite = (row: Record<string, unknown>): InviteRow => ({
  id: String(row['id']),
  coach_user_id: String(row['coach_user_id']),
  email: (row['email'] as string | null) ?? null,
  token_hash: String(row['token_hash']),
  created_at: String(row['created_at']),
  expires_at: String(row['expires_at']),
  accepted_at: (row['accepted_at'] as string | null) ?? null,
  accepted_by: (row['accepted_by'] as string | null) ?? null,
  accepted_relationship_id: (row['accepted_relationship_id'] as string | null) ?? null,
  revoked_at: (row['revoked_at'] as string | null) ?? null,
});

export const asInviteWithCoach = (row: Record<string, unknown>): InviteWithCoach => ({
  ...asInvite(row),
  coach_member_id: String(row['coach_member_id']),
  coach_display_name: (row['coach_display_name'] as string | null) ?? null,
});

export const asNotification = (row: Record<string, unknown>): NotificationRow => ({
  id: String(row['id']),
  user_id: String(row['user_id']),
  kind: row['kind'] as NotificationKind,
  payload: (row['payload'] as Record<string, unknown>) ?? {},
  created_at: String(row['created_at']),
  read_at: (row['read_at'] as string | null) ?? null,
});

export function profilesQuery(trx: CoachingTransaction) {
  return trx
    .selectFrom('coaching_relationships as r')
    .innerJoin('member_profiles as cp', 'cp.user_id', 'r.coach_user_id')
    .innerJoin('member_profiles as lp', 'lp.user_id', 'r.client_user_id');
}

export type ProfilesQuery = ReturnType<typeof profilesQuery>;

export function applyRelationshipFilter(
  query: ProfilesQuery,
  userId: string,
  filter: RelationshipFilter,
): ProfilesQuery {
  let next = query.where((eb) =>
    eb.or([eb('r.coach_user_id', '=', userId), eb('r.client_user_id', '=', userId)]),
  );
  if (filter.role === 'coach') next = next.where('r.coach_user_id', '=', userId);
  if (filter.role === 'client') next = next.where('r.client_user_id', '=', userId);
  if (filter.status === 'open') {
    next = next.where('r.status', 'in', ['pending', 'active']);
  } else if (filter.status !== undefined) {
    next = next.where('r.status', '=', filter.status);
  }
  return next;
}
