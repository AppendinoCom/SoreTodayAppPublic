import type { CreateHostedPart } from '../hosting/hosted-part.js';

/** Nothing: everything this server does is in its public code (src/hosting/hosted-part.ts). */
export const createHostedPart: CreateHostedPart = () => ({
  verifiedApp: null,
  limitedApps: null,
  capabilities: null,
  registerRoutes: () => undefined,
  deleteAccount: () => Promise.resolve(0),
});
