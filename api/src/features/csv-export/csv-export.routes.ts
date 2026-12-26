import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { currentUser } from '../../plugins/auth.js';
import { authErrors, security } from '../../plugins/problem.schemas.js';
import { CSV_FILES, csvExportParams, csvExportQuery, csvText } from './csv-export.schemas.js';
import type { CsvExportService } from './csv-export.service.js';

export function registerCsvExportRoutes(app: FastifyInstance, service: CsvExportService): void {
  app.withTypeProvider<ZodTypeProvider>().get(
    '/v1/csv-export/:file',
    {
      onRequest: [app.auth('read'), app.requires()],
      schema: {
        tags: ['history'],
        operationId: 'exportCsv',
        summary:
          "The lifter's log as a CSV file: one row per logged set, weigh-in or body measurement",
        security,
        params: csvExportParams,
        querystring: csvExportQuery,
        response: {
          200: { description: 'The file', content: { 'text/csv': { schema: csvText } } },
          204: z.undefined().describe('There is nothing to write yet'),
          ...authErrors,
        },
      },
    },
    async (request, reply) => {
      const { file } = request.params;
      const text = await service.file(currentUser(request).id, file, request.query.time_zone);
      if (text === null) return reply.code(204).send();
      return reply
        .header('content-disposition', `attachment; filename="${CSV_FILES[file]}"`)
        .type('text/csv; charset=utf-8')
        .send(text);
    },
  );
}
