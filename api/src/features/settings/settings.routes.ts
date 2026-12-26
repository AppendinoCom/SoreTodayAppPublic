import type { FastifyInstance } from 'fastify';
import type { ZodTypeProvider } from 'fastify-type-provider-zod';
import { z } from 'zod';
import { withoutHealthSettings } from '../../engine/coaching/health-redaction.js';
import { actsForClient, currentUser } from '../../plugins/auth.js';
import { authErrors, problemSchema, security } from '../../plugins/problem.schemas.js';
import { instant } from '../../model/primitives.js';
import type { SettingsService } from './settings.service.js';

const settingResource = z
  .object({
    key: z.string().min(1).max(200),
    value: z.json(),
    updated_at: instant,
  })
  .meta({ id: 'Setting' });

const settingsList = z.object({ settings: z.array(settingResource) }).meta({ id: 'SettingsList' });

const settingsChange = z
  .object({
    changes: z
      .record(z.string().min(1).max(200), z.json().nullable())
      .describe('Settings by storage key; null forgets the key'),
  })
  .meta({ id: 'SettingsChange' });

export function registerSettingsRoutes(app: FastifyInstance, service: SettingsService): void {
  const typed = app.withTypeProvider<ZodTypeProvider>();
  const base = { tags: ['settings'], security };

  typed.get(
    '/v1/settings',
    {
      onRequest: [app.auth('read'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'listSettings',
        summary: "The lifter's synced app settings as key/value rows",
        description:
          'A coach acting for the client (`X-SoreToday-Client`) gets no `readinessPlan.<day>` rows: they hold the morning’s Readiness band and score.',
        response: { 200: settingsList, ...authErrors },
      },
    },
    async (request) => {
      const settings = await service.list(currentUser(request).id);
      return { settings: actsForClient(request) ? withoutHealthSettings(settings) : settings };
    },
  );

  typed.patch(
    '/v1/settings',
    {
      onRequest: [app.auth('write'), app.requires('sync')],
      schema: {
        ...base,
        operationId: 'changeSettings',
        summary:
          'Change synced app settings (app focus, units, Wellness, timers, plates…); null forgets a key',
        body: settingsChange,
        response: { 200: settingsList, ...authErrors, 409: problemSchema },
      },
    },
    async (request) => ({
      settings: await service.change(currentUser(request).id, request.body.changes),
    }),
  );
}
