import type {
  CoachingRepository,
  NotificationKind,
  RelationshipFilter,
  RelationshipStatus,
} from './coaching.repository.js';

export interface PersonView {
  user_id: string;
  member_id: string;
  display_name: string | null;
}

export interface RelationshipView {
  id: string;
  status: RelationshipStatus;
  initiated_by: 'coach' | 'invite';
  created_at: string;
  accepted_at: string | null;
  ended_at: string | null;
  coach: PersonView;
  client: PersonView;
}

export interface ActiveCoachView extends PersonView {
  relationship_id: string;
  since: string;
}

export interface CoachProfileView {
  user_id: string;
  member_id: string;
  display_name: string | null;
  coach: ActiveCoachView | null;
  /** Active clients this lifter coaches. */
  clients: number;
  /**
   * Whether the coach side of coaching shows: the lifter's "I'm a coach" setting, or any active
   * client (docs/adr/0005-coach-features.md).
   */
  coach_mode: boolean;
}

export type InviteStatus = 'pending' | 'accepted' | 'revoked' | 'expired';

export interface InviteView {
  id: string;
  email: string | null;
  status: InviteStatus;
  created_at: string;
  expires_at: string;
  accepted_at: string | null;
  revoked_at: string | null;
  relationship_id: string | null;
}

export interface CreatedInviteView extends InviteView {
  token: string;
  url: string;
}

export interface InvitePreviewView {
  id: string;
  email: string | null;
  expires_at: string;
  coach: PersonView;
  already_connected: boolean;
}

export interface NotificationView {
  id: string;
  kind: NotificationKind;
  payload: Record<string, unknown>;
  created_at: string;
  read_at: string | null;
}

export interface NotificationListView {
  notifications: NotificationView[];
  unread_count: number;
}

export interface NotificationReadInput {
  ids?: string[] | undefined;
}

export interface CreateInviteInput {
  email?: string | null | undefined;
  expires_in_days?: number | undefined;
}

export interface CoachingAccess {
  isActiveCoachOf(actorId: string, clientId: string): Promise<boolean>;
  isManagedByCoach(clientId: string): Promise<boolean>;
}

export interface CoachingService extends CoachingAccess {
  profile(userId: string): Promise<CoachProfileView>;
  updateProfile(
    userId: string,
    input: { display_name?: string | null | undefined },
  ): Promise<CoachProfileView>;
  relationships(userId: string, filter?: RelationshipFilter): Promise<RelationshipView[]>;
  request(userId: string, input: { member_id: string }): Promise<RelationshipView>;
  accept(userId: string, relationshipId: string): Promise<RelationshipView>;
  decline(userId: string, relationshipId: string): Promise<RelationshipView>;
  unlink(userId: string, relationshipId: string): Promise<void>;
  notifications(
    userId: string,
    options: { limit: number; unread_only: boolean },
  ): Promise<NotificationListView>;
  markNotificationsRead(
    userId: string,
    input: NotificationReadInput,
  ): Promise<{ unread_count: number }>;
  createInvite(userId: string, input: CreateInviteInput): Promise<CreatedInviteView>;
  listInvites(userId: string): Promise<InviteView[]>;
  revokeInvite(userId: string, inviteId: string): Promise<void>;
  previewInvite(userId: string, token: string): Promise<InvitePreviewView>;
  acceptInvite(
    userId: string,
    token: string,
  ): Promise<{ relationship: RelationshipView; already_connected: boolean }>;
  /** Removes all coaching rows of a lifter when their account is deleted. */
  purgeUser(userId: string): Promise<number>;
  /**
   * Files events about a coach's clients as the coach's notifications, each once by its key
   * (a finished workout, a planned session that passed).
   */
  recordClientEvents(coachId: string, events: readonly ClientEventNotice[]): Promise<void>;
}

export interface CoachingDeps {
  repository: CoachingRepository;
  now: () => Date;
  newId: () => string;
  /** Base URL of the web portal, used to build invite links. */
  webUrl: string;
  /** The lifter's "I'm a coach" setting (`coaching.coachMode`); off when left out. */
  coachModeSetting?: ((userId: string) => Promise<boolean>) | undefined;
}

/** An event about a client filed as a notification of their coach. */
export interface ClientEventNotice {
  kind: 'workout_finished' | 'planned_missed';
  /** Names the event; the same key is filed once. */
  key: string;
  at: string;
  payload: Record<string, unknown>;
}
