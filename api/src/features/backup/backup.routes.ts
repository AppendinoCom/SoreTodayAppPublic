import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import type { AppBackup } from '../../engine/backup/backup-format.js';
import type { BackupService } from './backup.service.js';
import { backupImportResult, backupInput } from './backup.schemas.js';

const backupDocument = z
  .looseObject({
    format: z.literal('soretoday.backup'),
    version: z.number().int(),
    exportedAt: z.string(),
  })
  .describe("The app's backup file (app/lib/domain/export/backup_codec.dart); the app imports it")
  .meta({ id: 'AppBackup' });

export function registerBackupRoutes(app: FastifyInstance, service: BackupService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();

  typed.get(
    '/v1/backup',
    {
      onRequest: [app.auth('read'), app.requires()],
      schema: {
        tags: ['backup'],
        operationId: 'exportBackup',
        summary: "Everything the server holds for the lifter, in the app's backup format",
        security,
        response: { 200: backupDocument, ...authErrors },
      },
    },
    async (request, reply) => {
      const backup = await service.export(currentUser(request).id);
      const day = backup.exportedAt.slice(0, 10);
      reply.header('content-disposition', `attachment; filename="soretoday-backup-${day}.json"`);
      // The backup interface has no index signature; the loose schema checks its frame only.
      const document: z.output<typeof backupDocument> = { ...backup };
      return document;
    },
  );

  typed.post(
    '/v1/backup',
    {
      onRequest: [app.auth('session'), app.requires('sync')],
      schema: {
        tags: ['backup'],
        operationId: 'importBackup',
        summary:
          "Import the app's backup file into the account through the sync rules; fails whole if the server holds newer rows",
        security,
        body: backupInput,
        response: {
          200: backupImportResult,
          ...authErrors,
          409: problemSchema,
        },
      },
    },
    (request) => service.import(currentUser(request).id, request.body as unknown as AppBackup),
  );
}
