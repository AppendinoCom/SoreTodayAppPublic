import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { newShareBody, shareChangeBody, shareResource } from './shares.schemas.js';
import type { ShareResource, SharesService } from './shares.service.js';

const found = (share: ShareResource | null): ShareResource => {
  if (share === null) throw new ApiError(404, 'not_found', 'No such share');
  return share;
};

const base = { tags: ['sharing'], security };
const params = z.object({ id: z.uuid() });
const errors = { ...authErrors, 404: problemSchema };

/** The lifter's own shares (ADR 0004): making and changing needs `publish`, listing and revoking never lock. */
export function registerSharesRoutes(app: FastifyInstance, service: SharesService): void {
  registerShareMaking(app, service);
  registerShareChanges(app, service);
}

function registerShareMaking(app: FastifyInstance, service: SharesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const publish = { onRequest: [app.auth('write'), app.requires('publish')] };

  typed.get(
    '/v1/shares',
    {
      onRequest: [app.auth('read'), app.requires()],
      schema: {
        ...base,
        operationId: 'listShares',
        summary: "The lifter's public links, newest first",
        response: { 200: z.object({ shares: z.array(shareResource) }), ...authErrors },
      },
    },
    async (request) => ({ shares: await service.list(currentUser(request).id) }),
  );

  typed.post(
    '/v1/shares',
    {
      ...publish,
      schema: {
        ...base,
        operationId: 'createShare',
        summary: 'Share a snapshot of a program, some routines or a folder on a public link',
        body: newShareBody,
        response: { 201: shareResource, ...errors },
      },
    },
    async (request, reply) =>
      reply.status(201).send(await service.create(currentUser(request).id, request.body)),
  );
}

function registerShareChanges(app: FastifyInstance, service: SharesService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const publish = { onRequest: [app.auth('write'), app.requires('publish')] };

  typed.patch(
    '/v1/shares/:id',
    {
      ...publish,
      schema: {
        ...base,
        operationId: 'changeShare',
        summary: 'Rename a share, change the name shown as author, list or unlist it',
        params,
        body: shareChangeBody,
        response: { 200: shareResource, ...errors },
      },
    },
    async (request) =>
      found(await service.change(currentUser(request).id, request.params.id, request.body)),
  );

  typed.post(
    '/v1/shares/:id/refresh',
    {
      ...publish,
      schema: {
        ...base,
        operationId: 'refreshShare',
        summary: 'Take the snapshot again from the program, routines or folder as they are now',
        params,
        response: { 200: shareResource, ...errors, 409: problemSchema },
      },
    },
    async (request) => found(await service.refresh(currentUser(request).id, request.params.id)),
  );

  typed.delete(
    '/v1/shares/:id',
    {
      onRequest: [app.auth('write'), app.requires()],
      schema: {
        ...base,
        operationId: 'revokeShare',
        summary: 'Revoke a share: the link and its page are gone at once',
        params,
        response: { 204: z.null(), ...errors },
      },
    },
    async (request, reply) => {
      if (!(await service.revoke(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such share');
      return reply.status(204).send(null);
    },
  );
}
