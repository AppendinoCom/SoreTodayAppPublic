import type { FastifyInstance } from 'fastify';
import type { Config } from './config.js';
import type { Database } from './db/database.js';
import type { UserScope } from './db/user-scope.js';
import type { HostedPart } from './hosting/hosted-part.js';
import { createAccountRepository } from './features/account/account.repository.js';
import { registerAccountRoutes } from './features/account/account.routes.js';
import { createAccountService } from './features/account/account.service.js';
import { createAuthAdmin, type AuthAdmin } from './features/account/auth-admin.js';
import { createAppleId, type AppleId } from './features/apple-sign-in/apple-id.js';
import { createAppleSignInRepository } from './features/apple-sign-in/apple-sign-in.repository.js';
import { registerAppleSignInRoutes } from './features/apple-sign-in/apple-sign-in.routes.js';
import { createAppleSignInService } from './features/apple-sign-in/apple-sign-in.service.js';
import { createApiKeysRepository } from './features/api-keys/api-keys.repository.js';
import { registerApiKeysRoutes } from './features/api-keys/api-keys.routes.js';
import {
  createApiKeysService,
  createApiKeyVerifier,
} from './features/api-keys/api-keys.service.js';
import { registerOAuthPublicRoutes } from './features/oauth/oauth.public.routes.js';
import { createOAuthRepository } from './features/oauth/oauth.repository.js';
import { registerOAuthRoutes } from './features/oauth/oauth.routes.js';
import { createOAuthService } from './features/oauth/oauth.service.js';
import { createOAuthVerifier } from './features/oauth/oauth.verifier.js';
import { withVerifiedApp } from './features/oauth/verified-app.js';
import { createOneTimeCodes, type OneTimeCodes } from './features/review-sign-in/one-time-codes.js';
import { registerReviewSignInRoutes } from './features/review-sign-in/review-sign-in.routes.js';
import {
  createReviewSignInService,
  isReviewAddress,
} from './features/review-sign-in/review-sign-in.service.js';
import { createGraphMailSender, type MailSender } from './features/sign-in-mail/graph-mail.js';
import {
  registerSignInMailRoutes,
  type SignInMailOptions,
} from './features/sign-in-mail/sign-in-mail.routes.js';

/**
 * The part of the composition root for the account, its API keys, the apps that sign in to it and
 * its sign-in mail, and the demo account of the stores' reviewers.
 */

interface AccountDeps {
  config: Config;
  db: Database;
  authAdmin: AuthAdmin | undefined;
  appleId: AppleId | undefined;
  warn: (context: object, message: string) => void;
  sendMail: MailSender | undefined;
  oneTimeCodes: OneTimeCodes | undefined;
  scope: UserScope;
  now: () => Date;
  newId: () => string;
  purgeCoaching: (userId: string) => Promise<number>;
  hosted: HostedPart;
}

/** Null where Supabase mails the codes itself (`SEND_EMAIL_HOOK_SECRET` in api/.env.example). */
function signInMailOf({ config, sendMail, now }: AccountDeps): SignInMailOptions | null {
  if (config.signInMail === null) return null;
  const { hookSecret, graph } = config.signInMail;
  return {
    ...{ hookSecret, now },
    send: sendMail ?? createGraphMailSender(graph, { now }),
    isSilentFor: (email) => isReviewAddress(email, config.review.email),
  };
}

/** Null without a review account: its route then does not exist (`REVIEW_EMAIL`). */
function reviewSignInOf({ config, oneTimeCodes, now, warn }: AccountDeps) {
  const { email, code } = config.review;
  if (email === null || code === null || config.serviceRoleKey === undefined) return null;
  return createReviewSignInService({
    ...{ email, code, now, warn },
    oneTimeCodes:
      oneTimeCodes ?? createOneTimeCodes(config.supabaseInternalUrl, config.serviceRoleKey),
  });
}

function appleSignInOf({ config, db, appleId, now, warn }: AccountDeps) {
  const { key, clientIds } = config.appleSignIn;
  return createAppleSignInService({
    repository: createAppleSignInRepository(db),
    apple: appleId ?? (key === null ? null : createAppleId(key, { now })),
    ...{ clientIds, now, warn },
  });
}

export function createAccountServices(deps: AccountDeps) {
  const { config, db, authAdmin, scope, now, newId, purgeCoaching, hosted } = deps;
  const repository = createApiKeysRepository();
  const oauthRepository = createOAuthRepository();
  const appleSignIn = appleSignInOf(deps);
  return {
    account: createAccountService({
      scope,
      repository: createAccountRepository(),
      authAdmin: authAdmin ?? createAuthAdmin(config.supabaseInternalUrl, config.serviceRoleKey),
      purgeCoaching,
      deleteHosted: hosted.deleteAccount,
      revokeAppleSignIn: (userId) => appleSignIn.revoke(userId),
    }),
    appleSignIn,
    apiKeys: createApiKeysService({
      ...{ scope, repository, now, newId },
      maxPerUser: config.apiKeys.maxPerUser,
    }),
    apiKeyVerifier: createApiKeyVerifier(db, repository, now),
    /** Null where nobody signs in to the MCP server: it has no public address. */
    oauth:
      config.oauth === null
        ? null
        : withVerifiedApp(
            createOAuthService({
              ...{ db, scope, now, newId },
              ...{ repository: oauthRepository, ...config.oauth },
            }),
            hosted.verifiedApp,
          ),
    connectedApps: createOAuthVerifier(db, oauthRepository, now),
    signInMail: signInMailOf(deps),
    reviewSignIn: reviewSignInOf(deps),
  };
}

export function registerAccount(
  app: FastifyInstance,
  services: ReturnType<typeof createAccountServices> & { now: () => Date; hosted: HostedPart },
  config: Config,
): void {
  registerApiKeysRoutes(app, services.apiKeys);
  registerAccountRoutes(app, services.account);
  registerAppleSignInRoutes(app, services.appleSignIn);
  if (services.oauth !== null && config.oauth !== null) {
    registerOAuthRoutes(app, services.oauth, services.hosted.verifiedApp?.clientId);
    registerOAuthPublicRoutes(app, services.oauth, {
      issuer: config.oauth.issuer,
      webUrl: config.webUrl,
      perMinute: config.rateLimit.publicPerMinute,
      now: services.now,
    });
  }
  if (services.signInMail !== null) registerSignInMailRoutes(app, services.signInMail);
  if (services.reviewSignIn !== null) {
    registerReviewSignInRoutes(app, services.reviewSignIn, {
      perMinute: config.rateLimit.publicPerMinute,
    });
  }
}
