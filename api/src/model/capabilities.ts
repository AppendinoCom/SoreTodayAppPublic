/** The words of ADR 0002 that the contract and the instance document share. */

/** Named after what they open, never after a price list. Clients ignore names they do not know. */
export const CAPABILITY_NAMES = ['sync', 'api', 'coach', 'coach_api', 'publish'] as const;
export type CapabilityName = (typeof CAPABILITY_NAMES)[number];

/**
 * Why the account has the capability; `instance`: the server grants it to everyone. A `trial` with
 * no end has not begun: its first use begins it.
 */
export const CAPABILITY_SOURCES = ['instance', 'subscription', 'coach', 'grant', 'trial'] as const;
export type CapabilitySource = (typeof CAPABILITY_SOURCES)[number];

/** How the server decides: everything for everyone, or by what each account has. */
export const ENTITLEMENTS_MODES = ['open', 'managed'] as const;
export type EntitlementsMode = (typeof ENTITLEMENTS_MODES)[number];
