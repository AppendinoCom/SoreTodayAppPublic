import { z } from 'zod';
import { tool } from './tool.js';

const relationshipId = z.uuid().describe('Relationship id from list_coach_relationships');
const token = z
  .string()
  .min(10)
  .max(200)
  .describe('The token from a coach invite link (the part after /invite/)');

export const getCoachProfile = tool({
  name: 'get_coach_profile',
  title: 'Get coaching profile',
  description:
    'The signed-in lifter’s shareable member id, display name and active coach, if any. Give the member id to a coach so they can send a request.',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return api.get<Record<string, unknown>>('v1/coach/profile');
  },
});

export const updateCoachProfile = tool({
  name: 'update_coach_profile',
  title: 'Update coaching profile',
  description: 'Changes the display name a coach or client sees next to the member id.',
  access: 'write',
  input: z.object({ display_name: z.string().trim().max(80).nullable().optional() }),
  async run({ api }, change) {
    return api.send<Record<string, unknown>>('PATCH', 'v1/coach/profile', change);
  },
});

export const listCoachRelationships = tool({
  name: 'list_coach_relationships',
  title: 'List coaching links',
  description:
    'Coaching links where the caller is coach or client: pending requests, active links and history. For an active link, pass the client’s user_id as `client_id` to any other tool to read or manage that client’s training. For a pending request where the caller is the client, accept or decline it by its id.',
  access: 'read',
  input: z.object({
    role: z
      .enum(['coach', 'client'])
      .optional()
      .describe('Only links where the caller is this side'),
    status: z
      .enum(['pending', 'active', 'ended', 'declined', 'open'])
      .optional()
      .describe('open = pending or active'),
  }),
  async run({ api }, query) {
    return api.get<Record<string, unknown>>('v1/coach/relationships', query);
  },
});

export const requestCoaching = tool({
  name: 'request_coaching',
  title: 'Request to coach a member',
  description:
    'Asks the lifter with this member id to be their coach. The client sees the request and must accept it before any client data is reachable.',
  access: 'write',
  input: z.object({
    member_id: z
      .string()
      .min(1)
      .max(24)
      .describe('The client’s member id, with or without the dash'),
  }),
  async run({ api }, input) {
    return api.send<Record<string, unknown>>('POST', 'v1/coach/relationships/request', input);
  },
});

export const acceptCoaching = tool({
  name: 'accept_coach_request',
  title: 'Accept a coach request',
  description:
    'As the client: accepts a pending coach request. The coach is notified that the client joined.',
  access: 'write',
  input: z.object({ relationship_id: relationshipId }),
  async run({ api }, { relationship_id }) {
    return api.send<Record<string, unknown>>(
      'POST',
      `v1/coach/relationships/${encodeURIComponent(relationship_id)}/accept`,
    );
  },
});

export const declineCoaching = tool({
  name: 'decline_coach_request',
  title: 'Decline a coach request',
  description: 'As the client: declines a pending coach request.',
  access: 'write',
  input: z.object({ relationship_id: relationshipId }),
  async run({ api }, { relationship_id }) {
    return api.send<Record<string, unknown>>(
      'POST',
      `v1/coach/relationships/${encodeURIComponent(relationship_id)}/decline`,
    );
  },
});

export const endCoaching = tool({
  name: 'end_coaching',
  title: 'Unlink a coaching link',
  description:
    'Either side can cancel a pending request or end an active coaching link. Access to the client’s data ends immediately and the other side is notified.',
  access: 'delete',
  input: z.object({ relationship_id: relationshipId }),
  async run({ api }, { relationship_id }) {
    await api.send<null>('DELETE', `v1/coach/relationships/${encodeURIComponent(relationship_id)}`);
    return { ended: relationship_id };
  },
});

export const listCoachNotifications = tool({
  name: 'list_coach_notifications',
  title: 'List coaching notifications',
  description:
    'What happened with the clients and links, newest first, with the unread count: finished workouts, missed sessions, requests, clients who joined, declined requests and ended links.',
  access: 'read',
  input: z.object({
    limit: z.number().int().min(1).max(200).optional(),
    unread_only: z.boolean().optional(),
  }),
  async run({ api }, { limit, unread_only }) {
    return api.get<Record<string, unknown>>('v1/coach/notifications', { limit, unread_only });
  },
});

export const markCoachNotificationsRead = tool({
  name: 'mark_coach_notifications_read',
  title: 'Mark coaching notifications read',
  description: 'Marks the given notification ids read, or every notification when ids is left out.',
  access: 'write',
  input: z.object({ ids: z.array(z.uuid()).max(500).optional() }),
  async run({ api }, { ids }) {
    return api.send<Record<string, unknown>>(
      'POST',
      'v1/coach/notifications/read',
      ids === undefined ? {} : { ids },
    );
  },
});

export const createCoachInvite = tool({
  name: 'create_coach_invite',
  title: 'Create a coach invite link',
  description:
    'Makes a single-use invite link (web URL + token) a new or existing lifter opens after signing in; they confirm the link and the coach is notified. Optional email is only a hint for the client sharing the link. The token is shown only in this answer.',
  access: 'write',
  input: z.object({
    email: z.email().max(320).nullable().optional(),
    expires_in_days: z.number().int().min(1).max(90).optional().describe('Default 14'),
  }),
  async run({ api }, input) {
    return api.send<Record<string, unknown>>('POST', 'v1/coach/invites', input);
  },
});

export const listCoachInvites = tool({
  name: 'list_coach_invites',
  title: 'List coach invite links',
  description: 'Invite links the caller made, newest first, with their status (no tokens).',
  access: 'read',
  input: z.object({}),
  async run({ api }) {
    return api.get<Record<string, unknown>>('v1/coach/invites');
  },
});

export const revokeCoachInvite = tool({
  name: 'revoke_coach_invite',
  title: 'Revoke a coach invite link',
  description: 'Revokes a pending invite link so it can no longer be accepted.',
  access: 'delete',
  input: z.object({ invite_id: z.uuid() }),
  async run({ api }, { invite_id }) {
    await api.send<null>('DELETE', `v1/coach/invites/${encodeURIComponent(invite_id)}`);
    return { revoked: invite_id };
  },
});

export const previewCoachInvite = tool({
  name: 'preview_coach_invite',
  title: 'Preview a coach invite link',
  description:
    'After signing in from an invite link: shows which coach invited the caller and whether the link can be accepted.',
  access: 'read',
  input: z.object({ token }),
  async run({ api }, input) {
    return api.send<Record<string, unknown>>('POST', 'v1/coach/invites/preview', input);
  },
});

export const acceptCoachInvite = tool({
  name: 'accept_coach_invite',
  title: 'Accept a coach invite link',
  description:
    'Confirms that the signed-in lifter wants to be managed by the coach who made the invite link. The coach gets a notification.',
  access: 'write',
  input: z.object({ token }),
  async run({ api }, input) {
    return api.send<Record<string, unknown>>('POST', 'v1/coach/invites/accept', input);
  },
});

export const coachingTools = [
  getCoachProfile,
  updateCoachProfile,
  listCoachRelationships,
  requestCoaching,
  acceptCoaching,
  declineCoaching,
  endCoaching,
  listCoachNotifications,
  markCoachNotificationsRead,
  createCoachInvite,
  listCoachInvites,
  revokeCoachInvite,
  previewCoachInvite,
  acceptCoachInvite,
];
