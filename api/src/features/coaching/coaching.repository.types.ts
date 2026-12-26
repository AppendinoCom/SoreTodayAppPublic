import type { Transaction } from 'kysely';
import type { DB } from '../../db/generated/database.js';

export type CoachingTransaction = Transaction<DB>;
export type RelationshipStatus = 'pending' | 'active' | 'ended' | 'declined';
export type RelationshipRole = 'coach' | 'client';

export interface MemberProfileRow {
  user_id: string;
  member_id: string;
  display_name: string | null;
  created_at: string;
  updated_at: string;
}

export interface RelationshipRow {
  id: string;
  coach_user_id: string;
  client_user_id: string;
  status: RelationshipStatus;
  initiated_by: 'coach' | 'invite';
  created_at: string;
  accepted_at: string | null;
  ended_at: string | null;
  ended_by: string | null;
}

export interface RelationshipWithProfiles extends RelationshipRow {
  coach_member_id: string;
  coach_display_name: string | null;
  client_member_id: string;
  client_display_name: string | null;
}

export interface InviteRow {
  id: string;
  coach_user_id: string;
  email: string | null;
  token_hash: string;
  created_at: string;
  expires_at: string;
  accepted_at: string | null;
  accepted_by: string | null;
  accepted_relationship_id: string | null;
  revoked_at: string | null;
}

export interface InviteWithCoach extends InviteRow {
  coach_member_id: string;
  coach_display_name: string | null;
}

export type NotificationKind =
  | 'coach_request'
  | 'client_joined'
  | 'request_declined'
  | 'coach_ended'
  | 'client_left'
  | 'workout_finished'
  | 'planned_missed';

export interface NotificationRow {
  id: string;
  user_id: string;
  kind: NotificationKind;
  payload: Record<string, unknown>;
  created_at: string;
  read_at: string | null;
}

export interface RelationshipFilter {
  role?: RelationshipRole | undefined;
  status?: RelationshipStatus | 'open' | undefined;
}

export interface RelationshipPatch {
  status?: RelationshipStatus;
  accepted_at?: string | null;
  ended_at?: string | null;
  ended_by?: string | null;
}

export interface InvitePatch {
  accepted_at?: string;
  accepted_by?: string;
  accepted_relationship_id?: string;
  revoked_at?: string;
}

export interface CoachingRepository {
  transaction<T>(work: (trx: CoachingTransaction) => Promise<T>): Promise<T>;
  profileByUser(trx: CoachingTransaction, userId: string): Promise<MemberProfileRow | null>;
  profileByMemberId(trx: CoachingTransaction, memberId: string): Promise<MemberProfileRow | null>;
  insertProfile(trx: CoachingTransaction, row: MemberProfileRow): Promise<MemberProfileRow | null>;
  updateDisplayName(
    trx: CoachingTransaction,
    userId: string,
    displayName: string | null,
    at: string,
  ): Promise<MemberProfileRow | null>;
  relationship(
    trx: CoachingTransaction,
    id: string,
    lock?: boolean,
  ): Promise<RelationshipRow | null>;
  relationshipWithProfiles(
    trx: CoachingTransaction,
    id: string,
  ): Promise<RelationshipWithProfiles | null>;
  relationshipsWithProfiles(
    trx: CoachingTransaction,
    userId: string,
    filter?: RelationshipFilter,
  ): Promise<RelationshipWithProfiles[]>;
  openLinksBetween(
    trx: CoachingTransaction,
    first: string,
    second: string,
  ): Promise<RelationshipRow[]>;
  activeLinkForClient(
    trx: CoachingTransaction,
    clientId: string,
    lock?: boolean,
  ): Promise<RelationshipRow | null>;
  pendingLinksForClient(
    trx: CoachingTransaction,
    clientId: string,
    exceptId: string,
  ): Promise<RelationshipRow[]>;
  insertRelationship(trx: CoachingTransaction, row: RelationshipRow): Promise<RelationshipRow>;
  updateRelationship(trx: CoachingTransaction, id: string, patch: RelationshipPatch): Promise<void>;
  hasActiveLink(coachId: string, clientId: string): Promise<boolean>;
  isClientManaged(clientId: string): Promise<boolean>;
  insertInvite(trx: CoachingTransaction, row: InviteRow): Promise<void>;
  inviteByHash(
    trx: CoachingTransaction,
    hash: string,
    lock?: boolean,
  ): Promise<InviteWithCoach | null>;
  inviteWithCoach(trx: CoachingTransaction, id: string): Promise<InviteWithCoach | null>;
  invitesByCoach(trx: CoachingTransaction, coachId: string): Promise<InviteRow[]>;
  updateInvite(trx: CoachingTransaction, id: string, patch: InvitePatch): Promise<void>;
  /** Adds a notification; one with a `dedupe_key` the user already has is left out. */
  insertNotification(
    trx: CoachingTransaction,
    row: Omit<NotificationRow, 'read_at'> & { dedupe_key?: string | undefined },
  ): Promise<void>;
  notifications(
    trx: CoachingTransaction,
    userId: string,
    options: { limit: number; unreadOnly: boolean },
  ): Promise<NotificationRow[]>;
  unreadNotificationCount(trx: CoachingTransaction, userId: string): Promise<number>;
  markNotificationsRead(
    trx: CoachingTransaction,
    userId: string,
    ids: readonly string[] | undefined,
    at: string,
  ): Promise<void>;
  /** Deletes every coaching row of a lifter (for account deletion); returns how many went. */
  purgeUser(trx: CoachingTransaction, userId: string): Promise<number>;
}
