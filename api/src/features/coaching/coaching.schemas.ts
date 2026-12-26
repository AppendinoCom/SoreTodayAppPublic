import { z } from 'zod';

export const relationshipStatus = z.enum(['pending', 'active', 'ended', 'declined']);
export const relationshipRole = z.enum(['coach', 'client']);

export const personResource = z
  .object({
    user_id: z.uuid(),
    member_id: z
      .string()
      .regex(/^[A-HJ-NP-Z2-9]{8}$/)
      .describe('Shareable member id'),
    display_name: z.string().nullable(),
  })
  .meta({ id: 'CoachingPerson' });

export const relationshipResource = z
  .object({
    id: z.uuid(),
    status: relationshipStatus,
    initiated_by: z.enum(['coach', 'invite']),
    created_at: z.string(),
    accepted_at: z.string().nullable(),
    ended_at: z.string().nullable(),
    coach: personResource,
    client: personResource,
  })
  .meta({ id: 'CoachRelationship' });

export const activeCoachResource = personResource
  .extend({
    relationship_id: z.uuid(),
    since: z.string(),
  })
  .meta({ id: 'ActiveCoach' });

export const coachProfileResource = z
  .object({
    user_id: z.uuid(),
    member_id: z.string(),
    display_name: z.string().nullable(),
    coach: activeCoachResource.nullable(),
    clients: z.number().int().min(0).describe('Active clients this lifter coaches'),
    coach_mode: z
      .boolean()
      .describe(
        'Whether the coach side shows: the setting coaching.coachMode is on, or there is an active client',
      ),
  })
  .meta({ id: 'CoachProfile' });

export const profileChangeBody = z
  .object({
    display_name: z.string().trim().max(80).nullable().optional(),
  })
  .meta({ id: 'CoachProfileChange' });

export const relationshipRequestQuery = z.object({
  role: relationshipRole.optional().describe('Only links where the caller is this side'),
  status: z
    .enum(['pending', 'active', 'ended', 'declined', 'open'])
    .optional()
    .describe('`open` is pending or active'),
});

export const memberRequestInput = z
  .object({
    member_id: z
      .string()
      .min(1)
      .max(24)
      .describe('The client’s member id, with or without the dash'),
  })
  .meta({ id: 'CoachRequestInput' });

export const inviteCreateInput = z
  .object({
    email: z.email().max(320).nullable().optional().describe('Optional hint; no e-mail is sent'),
    expires_in_days: z.number().int().min(1).max(90).optional().describe('Default 14'),
  })
  .meta({ id: 'CoachInviteCreate' });

export const inviteTokenInput = z
  .object({ token: z.string().min(10).max(200) })
  .meta({ id: 'CoachInviteToken' });

export const inviteResource = z
  .object({
    id: z.uuid(),
    email: z.string().nullable(),
    status: z.enum(['pending', 'accepted', 'revoked', 'expired']),
    created_at: z.string(),
    expires_at: z.string(),
    accepted_at: z.string().nullable(),
    revoked_at: z.string().nullable(),
    relationship_id: z.uuid().nullable(),
  })
  .meta({ id: 'CoachInvite' });

export const createdInviteResource = inviteResource
  .extend({
    token: z.string().describe('The secret in the link; shown only once'),
    url: z.string().describe('Web invite link'),
  })
  .meta({ id: 'CreatedCoachInvite' });

export const invitePreviewResource = z
  .object({
    id: z.uuid(),
    email: z.string().nullable(),
    expires_at: z.string(),
    coach: personResource,
    already_connected: z.boolean(),
  })
  .meta({ id: 'CoachInvitePreview' });

export const inviteAcceptResource = z
  .object({
    relationship: relationshipResource,
    already_connected: z.boolean(),
  })
  .meta({ id: 'CoachInviteAccepted' });

export const notificationKind = z.enum([
  'coach_request',
  'client_joined',
  'request_declined',
  'coach_ended',
  'client_left',
  'workout_finished',
  'planned_missed',
]);

export const notificationResource = z
  .object({
    id: z.uuid(),
    kind: notificationKind,
    payload: z.record(z.string(), z.unknown()),
    created_at: z.string(),
    read_at: z.string().nullable(),
  })
  .meta({ id: 'CoachNotification' });

export const notificationListResource = z
  .object({
    notifications: z.array(notificationResource),
    unread_count: z.number().int().min(0),
  })
  .meta({ id: 'CoachNotificationList' });

export const notificationsQuery = z.object({
  limit: z.coerce.number().int().min(1).max(200).default(50),
  unread_only: z
    .enum(['true', 'false'])
    .optional()
    .transform((value) => value === 'true'),
});

export const notificationsReadInput = z
  .object({
    ids: z.array(z.uuid()).max(500).optional().describe('Leave out to mark every notification'),
  })
  .meta({ id: 'CoachNotificationsRead' });

export const unreadCountResource = z
  .object({ unread_count: z.number().int().min(0) })
  .meta({ id: 'CoachUnreadCount' });
