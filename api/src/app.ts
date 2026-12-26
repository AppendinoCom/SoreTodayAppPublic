import cors from '@fastify/cors';
import swagger from '@fastify/swagger';
import Fastify, { type FastifyInstance, type FastifyServerFactory } from 'fastify';
import {
  jsonSchemaTransform,
  jsonSchemaTransformObject,
  serializerCompiler,
  validatorCompiler,
} from 'fastify-type-provider-zod';
import { createServices, registerRoutes } from './composition.js';
import type { AuthAdmin } from './features/account/auth-admin.js';
import type { AppleId } from './features/apple-sign-in/apple-id.js';
import {
  DEFAULT_LIBRARY_PATH,
  loadExerciseLibrary,
  type ExerciseLibrary,
} from './library/exercise-library.js';
import { DEFAULT_CATALOG_PATH, loadPlanCatalog, type PlanCatalog } from './library/plan-catalog.js';
import type { Config } from './config.js';
import { createDatabase, type Database } from './db/database.js';
import { createTokenVerifier, type TokenVerifier } from './features/auth/token-verifier.js';
import type { CapabilityProvider } from './features/capabilities/capabilities.js';
import type { OneTimeCodes } from './features/review-sign-in/one-time-codes.js';
import type { MailSender } from './features/sign-in-mail/graph-mail.js';
import type { CreateHostedPart } from './hosting/hosted-part.js';
import { authPlugin } from './plugins/auth.js';
import { capabilityPlugin } from './plugins/capabilities.js';
import { registerProblemDetails } from './plugins/problem-details.js';
import { registerRequestIdHeader, requestIdOptions } from './plugins/request-id.js';

/** Collaborators that tests replace; by default they are built from the configuration. */
export interface AppDependencies {
  /** When supplied the caller owns it and closes it; otherwise the app creates and closes its own. */
  db?: Database;
  tokenVerifier?: TokenVerifier;
  /** Clock of the services. */
  now?: () => Date;
  /** Ids the server makes; random UUIDs by default. */
  newId?: () => string;
  /** Read from `EXERCISE_LIBRARY_PATH` (or the app's file) by default. */
  library?: ExerciseLibrary;
  /** Read from `PLAN_CATALOG_PATH` (or the app's files) by default. */
  planCatalog?: PlanCatalog;
  authAdmin?: AuthAdmin;
  /** Apple's side of Sign in with Apple; Apple itself by default, with a key. */
  appleId?: AppleId;
  /** Mails the sign-in codes; Microsoft Graph by default. */
  sendMail?: MailSender;
  /** Makes the review account's one-time codes; Supabase by default, with a service-role key. */
  oneTimeCodes?: OneTimeCodes;
  /** Clock of the rate limits, in ms. */
  nowMs?: () => number;
  /** What accounts may do; by default the provider of `ENTITLEMENTS_MODE`. */
  capabilities?: CapabilityProvider;
  /** Slugs of public links; random by default. */
  newSlug?: () => string;
  /** What only the hosted server has (src/hosting/hosted-part.ts); that of src/hosted by default. */
  hostedPart?: CreateHostedPart;
  /** Where the log goes; standard output by default. Tests read it. */
  logStream?: { write(line: string): void };
  /** Makes the HTTP server; Fastify's own by default (server-with-mcp.ts puts MCP in front). */
  serverFactory?: FastifyServerFactory;
}

async function registerDocsAndCors(app: FastifyInstance, config: Config): Promise<void> {
  await app.register(cors, {
    origin: config.corsOrigins,
    methods: ['GET', 'HEAD', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Authorization', 'Content-Type', 'X-Request-Id', 'X-SoreToday-Client'],
    exposedHeaders: ['X-Request-Id'],
    maxAge: 600,
  });
  await app.register(swagger, {
    openapi: {
      openapi: '3.1.0',
      info: { title: 'Sore Today API', version: '0.1.0' },
      components: {
        securitySchemes: {
          bearerAuth: {
            type: 'http',
            scheme: 'bearer',
            description:
              'An API key `stk_…` made in the settings, the token of a connected app, or a Supabase access token (the app)',
          },
        },
      },
    },
    transform: jsonSchemaTransform,
    transformObject: jsonSchemaTransformObject,
  });
}

/** The exercises and the ready plans, from their files unless a test brings its own. */
async function loadCatalogs(app: FastifyInstance, config: Config, given: AppDependencies) {
  const warn = (message: string) => app.log.warn(message);
  const library =
    given.library ??
    (await loadExerciseLibrary(config.exerciseLibraryPath ?? DEFAULT_LIBRARY_PATH, warn));
  const planCatalog =
    given.planCatalog ??
    (await loadPlanCatalog(config.planCatalog.path ?? DEFAULT_CATALOG_PATH, warn));
  return { library, planCatalog };
}

/** Builds the Fastify app without listening, so tests and the OpenAPI generator can reuse it. */
export async function buildApp(
  config: Config,
  dependencies: AppDependencies = {},
): Promise<FastifyInstance> {
  const app = Fastify({
    ...requestIdOptions,
    // A full push of a long training log is a few megabytes.
    bodyLimit: 20 * 1024 * 1024,
    trustProxy: config.trustProxy,
    ...(dependencies.serverFactory && { serverFactory: dependencies.serverFactory }),
    logger: {
      level: config.logLevel,
      // Training data is health data: request bodies are never logged (ENGINEERING_STANDARDS §7).
      redact: ['req.headers.authorization', 'req.headers.cookie'],
      ...(dependencies.logStream && { stream: dependencies.logStream }),
    },
  });
  app.setValidatorCompiler(validatorCompiler);
  app.setSerializerCompiler(serializerCompiler);
  registerRequestIdHeader(app);
  registerProblemDetails(app);

  await registerDocsAndCors(app, config);

  if (config.databaseSsl.mode === 'insecure') {
    app.log.warn('DATABASE_SSL_INSECURE=true: database TLS certificate is NOT verified');
  }
  // The pool connects lazily, so building the app never needs a running database.
  const db = dependencies.db ?? createDatabase(config.databaseUrl, config.databaseSsl);
  if (dependencies.db === undefined) app.addHook('onClose', () => db.destroy());

  const catalogs = await loadCatalogs(app, config, dependencies);
  const services = createServices(config, db, {
    ...catalogs,
    now: dependencies.now,
    newId: dependencies.newId,
    authAdmin: dependencies.authAdmin,
    appleId: dependencies.appleId,
    warn: (context, message) => app.log.warn(context, message),
    sendMail: dependencies.sendMail,
    oneTimeCodes: dependencies.oneTimeCodes,
    capabilities: dependencies.capabilities,
    newSlug: dependencies.newSlug,
    hostedPart: dependencies.hostedPart,
  });
  await app.register(authPlugin, {
    verifier: dependencies.tokenVerifier ?? createTokenVerifier(config),
    apiKeys: services.apiKeyVerifier,
    connectedApps: services.connectedApps,
    limitedApps: services.hosted.limitedApps,
    clientAccess: services.coaching,
    rateLimit: config.rateLimit,
    ...(dependencies.nowMs && { nowMs: dependencies.nowMs }),
  });
  await app.register(capabilityPlugin, { provider: services.capabilities });
  registerRoutes(app, db, services, config);
  return app;
}
