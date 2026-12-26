import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentActor } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import {
  coachProfileResource,
  createdInviteResource,
  inviteAcceptResource,
  inviteCreateInput,
  invitePreviewResource,
  inviteResource,
  inviteTokenInput,
  memberRequestInput,
  notificationListResource,
  notificationsQuery,
  notificationsReadInput,
  profileChangeBody,
  relationshipRequestQuery,
  relationshipResource,
  unreadCountResource,
} from './coaching.schemas.js';
import type { CoachingService } from './coaching.service.js';

const relationshipParams = z.object({ id: z.uuid() });
const inviteParams = z.object({ id: z.uuid() });
const base = { tags: ['coaching'], security };
const withNotFound = { ...authErrors, 404: problemSchema };
const withConflict = { ...withNotFound, 409: problemSchema };

function registerProfileRoutes(app: FastifyInstance, service: CoachingService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/coach/profile',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'getCoachProfile',
        summary: 'Own member id and the coach managing this account, if any',
        response: { 200: coachProfileResource, ...authErrors },
      },
    },
    (request) => service.profile(currentActor(request).id),
  );
  typed.patch(
    '/v1/coach/profile',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'changeCoachProfile',
        summary: 'Change the display name shown to a coach or client',
        body: profileChangeBody,
        response: { 200: coachProfileResource, ...authErrors },
      },
    },
    (request) => service.updateProfile(currentActor(request).id, request.body),
  );
}

function registerRelationshipList(app: FastifyInstance, service: CoachingService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/coach/relationships',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listCoachRelationships',
        summary: 'Coaching links where the caller is coach or client',
        querystring: relationshipRequestQuery,
        response: {
          200: z.object({ relationships: z.array(relationshipResource) }),
          ...authErrors,
        },
      },
    },
    async (request) => ({
      relationships: await service.relationships(currentActor(request).id, request.query),
    }),
  );
  typed.post(
    '/v1/coach/relationships/request',
    {
      onRequest: [app.auth('write'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'requestCoaching',
        summary: 'Ask a member, by their member id, to become their coach',
        body: memberRequestInput,
        response: { 201: relationshipResource, ...withConflict },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.request(currentActor(request).id, request.body)),
  );
}

function registerRelationshipAnswers(app: FastifyInstance, service: CoachingService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  for (const action of ['accept', 'decline'] as const) {
    typed.post(
      `/v1/coach/relationships/:id/${action}`,
      {
        // Saying no to a coach never locks.
        onRequest: [
          app.auth('write'),
          action === 'decline' ? app.requires() : app.requires('sync'),
        ],
        schema: {
          ...base,
          operationId: action === 'accept' ? 'acceptCoaching' : 'declineCoaching',
          summary:
            action === 'accept'
              ? 'Accept a coach’s pending request (the client only)'
              : 'Decline a coach’s pending request (the client only)',
          params: relationshipParams,
          response: { 200: relationshipResource, ...withConflict },
        },
      },
      (request) =>
        action === 'accept'
          ? service.accept(currentActor(request).id, request.params.id)
          : service.decline(currentActor(request).id, request.params.id),
    );
  }
}

function registerRelationshipEnd(app: FastifyInstance, service: CoachingService): void {
  app.withTypeProvider<ZodTypeProvider>().delete(
    '/v1/coach/relationships/:id',
    {
      onRequest: [app.auth('write'), app.requires()],
      schema: {
        ...base,
        operationId: 'endCoaching',
        summary: 'Cancel a request or end an active coaching link (either side)',
        params: relationshipParams,
        response: { 204: z.null(), ...withConflict },
      },
    },
    async (request, reply) => {
      await service.unlink(currentActor(request).id, request.params.id);
      return reply.status(204).send(null);
    },
  );
}

function registerRelationshipRoutes(app: FastifyInstance, service: CoachingService): void {
  registerRelationshipList(app, service);
  registerRelationshipAnswers(app, service);
  registerRelationshipEnd(app, service);
}

function registerNotificationRoutes(
  app: FastifyInstance,
  service: CoachingService,
  refresh: (userId: string) => Promise<void>,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.get(
    '/v1/coach/notifications',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listCoachNotifications',
        summary:
          'Notifications about coaching requests, joined and leaving clients, finished workouts and missed planned sessions',
        querystring: notificationsQuery,
        response: { 200: notificationListResource, ...authErrors },
      },
    },
    async (request) => {
      const userId = currentActor(request).id;
      await refresh(userId);
      return service.notifications(userId, {
        limit: request.query.limit,
        unread_only: request.query.unread_only,
      });
    },
  );
  typed.post(
    '/v1/coach/notifications/read',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'markCoachNotificationsRead',
        summary: 'Mark given notifications, or all of them, as read',
        body: notificationsReadInput,
        response: { 200: unreadCountResource, ...authErrors },
      },
    },
    (request) => service.markNotificationsRead(currentActor(request).id, request.body),
  );
}

function registerInviteCreateRoutes(app: FastifyInstance, service: CoachingService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  typed.post(
    '/v1/coach/invites',
    {
      onRequest: [app.auth('write'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'createCoachInvite',
        summary: 'Make an invite link; the token and URL are shown only in this answer',
        body: inviteCreateInput,
        response: { 201: createdInviteResource, ...authErrors },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.createInvite(currentActor(request).id, request.body)),
  );
  typed.get(
    '/v1/coach/invites',
    {
      onRequest: [app.auth('read'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'listCoachInvites',
        summary: 'Invite links the caller made, newest first',
        response: { 200: z.object({ invites: z.array(inviteResource) }), ...authErrors },
      },
    },
    async (request) => ({ invites: await service.listInvites(currentActor(request).id) }),
  );
}

function registerInviteRevokeRoute(app: FastifyInstance, service: CoachingService): void {
  app.withTypeProvider<ZodTypeProvider>().delete(
    '/v1/coach/invites/:id',
    {
      onRequest: [app.auth('write'), app.requires('coach')],
      schema: {
        ...base,
        operationId: 'revokeCoachInvite',
        summary: 'Revoke a pending invite link',
        params: inviteParams,
        response: { 204: z.null(), ...withConflict },
      },
    },
    async (request, reply) => {
      await service.revokeInvite(currentActor(request).id, request.params.id);
      return reply.status(204).send(null);
    },
  );
}

function registerInviteLinkRoutes(app: FastifyInstance, service: CoachingService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const errors = { 200: invitePreviewResource, ...withConflict, 410: problemSchema };
  typed.post(
    '/v1/coach/invites/preview',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'previewCoachInvite',
        summary: 'Who invited the signed-in lifter, before they confirm',
        body: inviteTokenInput,
        response: errors,
      },
    },
    (request) => service.previewInvite(currentActor(request).id, request.body.token),
  );
  typed.post(
    '/v1/coach/invites/accept',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'acceptCoachInvite',
        summary: 'Confirm the coaching link after opening an invite link',
        body: inviteTokenInput,
        response: { ...errors, 200: inviteAcceptResource },
      },
    },
    (request) => service.acceptInvite(currentActor(request).id, request.body.token),
  );
}

function registerInviteRoutes(app: FastifyInstance, service: CoachingService): void {
  registerInviteCreateRoutes(app, service);
  registerInviteRevokeRoute(app, service);
  registerInviteLinkRoutes(app, service);
}

/**
 * `refreshNotifications` files what the coach's clients did lately (a finished workout, a missed
 * planned session) before the notifications are read.
 */
export function registerCoachingRoutes(
  app: FastifyInstance,
  service: CoachingService,
  refreshNotifications: (userId: string) => Promise<void> = async () => {},
): void {
  registerProfileRoutes(app, service);
  registerRelationshipRoutes(app, service);
  registerNotificationRoutes(app, service, refreshNotifications);
  registerInviteRoutes(app, service);
}
