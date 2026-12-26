import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { ApiError } from '../../plugins/api-error.js';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { instant, rowId } from '../../model/primitives.js';
import { routineFolderData } from '../../model/rows.js';
import type { RoutineFolderView, RoutineFoldersService } from './routine-folders.service.js';

const folderResource = routineFolderData
  .safeExtend({
    id: rowId,
    updated_at: instant,
    routine_ids: z.array(rowId).describe('The routines filed in it, in their order'),
  })
  .meta({ id: 'RoutineFolder' });

const folderName = z.string().trim().min(1).max(200);

const newFolderBody = z
  .object({ id: rowId.optional(), name: folderName })
  .meta({ id: 'NewRoutineFolder' });

const folderChangeBody = z
  .object({
    name: folderName.optional(),
    sort_order: z.number().int().min(0).optional().describe('Place among the folders, from 0'),
  })
  .meta({ id: 'RoutineFolderChange' });

const params = z.object({ id: rowId });
const base = { tags: ['routines'], security };
const writeErrors = { ...authErrors, 404: problemSchema, 409: problemSchema };

const found = (folder: RoutineFolderView | null): RoutineFolderView => {
  if (folder === null) throw new ApiError(404, 'not_found', 'No such routine folder');
  return folder;
};

function registerReads(app: FastifyInstance, service: RoutineFoldersService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const read = { onRequest: [app.auth('read'), app.requires('sync')] };
  typed.get(
    '/v1/routine-folders',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'listRoutineFolders',
        summary: "The folders of the lifter's routines, in their order, with their routines",
        response: { 200: z.object({ folders: z.array(folderResource) }), ...authErrors },
      },
    },
    async (request) => ({ folders: await service.list(currentUser(request).id) }),
  );
  typed.get(
    '/v1/routine-folders/:id',
    {
      ...read,
      schema: {
        ...base,
        operationId: 'getRoutineFolder',
        summary: 'One routine folder',
        params,
        response: { 200: folderResource, ...authErrors, 404: problemSchema },
      },
    },
    async (request) => found(await service.get(currentUser(request).id, request.params.id)),
  );
}

function registerWrites(app: FastifyInstance, service: RoutineFoldersService) {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const write = { onRequest: [app.auth('write'), app.requires('sync')] };
  typed.post(
    '/v1/routine-folders',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'createRoutineFolder',
        summary: 'Create a routine folder; it goes after the others',
        body: newFolderBody,
        response: { 201: folderResource, ...writeErrors },
      },
    },
    async (request, reply) => {
      const created = await service.create(currentUser(request).id, request.body);
      if (created === null) throw new ApiError(409, 'id_taken', 'A folder with this id exists');
      return reply.status(201).send(created);
    },
  );
  typed.patch(
    '/v1/routine-folders/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'changeRoutineFolder',
        summary: 'Rename a routine folder or move it among the folders',
        params,
        body: folderChangeBody,
        response: { 200: folderResource, ...writeErrors },
      },
    },
    async (request) =>
      found(await service.change(currentUser(request).id, request.params.id, request.body)),
  );
  typed.delete(
    '/v1/routine-folders/:id',
    {
      ...write,
      schema: {
        ...base,
        operationId: 'deleteRoutineFolder',
        summary: 'Delete a routine folder; its routines stay, in no folder',
        params,
        response: { 204: z.null(), ...writeErrors },
      },
    },
    async (request, reply) => {
      if (!(await service.remove(currentUser(request).id, request.params.id)))
        throw new ApiError(404, 'not_found', 'No such routine folder');
      return reply.status(204).send(null);
    },
  );
}

export function registerRoutineFoldersRoutes(
  app: FastifyInstance,
  service: RoutineFoldersService,
): void {
  registerReads(app, service);
  registerWrites(app, service);
}
