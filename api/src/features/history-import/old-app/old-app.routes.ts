import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../../plugins/problem.schemas.js';
import { oldAppFile, oldAppPreview, oldAppResult } from './old-app.schemas.js';
import type { OldAppImportService } from './old-app.service.js';

export function registerOldAppImportRoutes(
  app: FastifyInstance,
  service: OldAppImportService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['history'], security, body: oldAppFile };
  const errors = { ...authErrors, 400: problemSchema };

  typed.post(
    '/v1/old-app-import/preview',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'previewOldAppImport',
        summary:
          'What taking in an export of the old SoreToday app ("Export progress") would bring; writes nothing',
        response: { 200: oldAppPreview, ...errors },
      },
    },
    (request) => service.preview(currentUser(request).id, request.body),
  );

  typed.post(
    '/v1/old-app-import',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'importOldApp',
        summary:
          'Takes the program, log, notes and settings of the old SoreToday app in and makes its program the one the lifter follows; the same file again adds nothing',
        response: { 200: oldAppResult, ...errors },
      },
    },
    (request) => service.import(currentUser(request).id, request.body),
  );
}
