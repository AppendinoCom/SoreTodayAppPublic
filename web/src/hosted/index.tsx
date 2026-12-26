import type { HostedWeb } from '../hosting/hosted-web';

/** Nothing: everything this web does is in its public code (src/hosting/hosted-web.ts). */
export const hostedWeb: HostedWeb = {
  verifiedApp: () => null,
  pages: [],
  accountPage: null,
  capabilityNote: () => null,
};
