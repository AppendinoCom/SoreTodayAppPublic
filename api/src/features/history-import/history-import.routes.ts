import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import {
  historyFile,
  historyPreview,
  historyProblem,
  historyResult,
} from './history-import.schemas.js';
import type { HistoryImportService } from './history-import.service.js';

export function registerHistoryImportRoutes(
  app: FastifyInstance,
  service: HistoryImportService,
): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['history'], security, body: historyFile };
  const errors = { ...authErrors, 400: historyProblem };

  typed.post(
    '/v1/history-import/preview',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'previewHistoryImport',
        summary:
          "What taking in another app's export (Hevy, Strong, FitNotes, Fitbod, this app's CSV) would bring; writes nothing",
        response: { 200: historyPreview, ...errors },
      },
    },
    (request) => service.preview(currentUser(request).id, request.body),
  );

  typed.post(
    '/v1/history-import',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'importHistory',
        summary:
          "Takes another app's export into the log, all or nothing; the same file again adds nothing",
        response: { 200: historyResult, ...errors },
      },
    },
    (request) => service.import(currentUser(request).id, request.body),
  );
}
