/**
 * What an account may do on this server (ADR 0002). The one place that answers it: routes declare
 * the capability they need (`app.requires`) and clients read the list from
 * `GET /v1/account/capabilities`; nothing else in the code asks whether an account pays.
 */

import {
  CAPABILITY_NAMES,
  type CapabilityName,
  type CapabilitySource,
  type EntitlementsMode,
} from '../../model/capabilities.js';

export {
  CAPABILITY_NAMES,
  CAPABILITY_SOURCES,
  ENTITLEMENTS_MODES,
  type CapabilityName,
  type CapabilitySource,
  type EntitlementsMode,
} from '../../model/capabilities.js';

export interface Capability {
  name: CapabilityName;
  granted: boolean;
  /** Null when not granted. */
  source: CapabilitySource | null;
  /** When the grant ends (ISO 8601); null when it does not. */
  until: string | null;
}

/** What a refused account is told, when the server has more to say than that it is refused. */
export interface Refusal {
  /** One sentence for the lifter. */
  message: string;
  /** The page where the lifter sees what the account may do, and changes it. */
  helpUrl: string;
}

/** The port: what one account may do. */
export interface CapabilityProvider {
  readonly mode: EntitlementsMode;
  /**
   * The capabilities in the order of {@link CAPABILITY_NAMES}: all of them, or at least those in
   * `needed`, so a request that needs little is not kept waiting for the rest. Asking begins no trial.
   */
  of(userId: string, needed?: ReadonlySet<CapabilityName>): Promise<Capability[]>;
  /** Told when a request that used a trial which has not begun yet has worked. */
  begin?(userId: string, names: readonly CapabilityName[]): Promise<void>;
  /** Undefined when there is nothing to add. */
  refusal?(missing: CapabilityName): Refusal | undefined;
}

/** Everyone may do everything: every self-hosted instance. */
export function createOpenCapabilities(): CapabilityProvider {
  const all: Capability[] = CAPABILITY_NAMES.map((name) => ({
    name,
    granted: true,
    source: 'instance',
    until: null,
  }));
  return { mode: 'open', of: () => Promise.resolve(all.map((capability) => ({ ...capability }))) };
}

/** The provider of a mode; `managed` is decided by a part of the server that not every copy has. */
export function createCapabilityProvider(
  mode: EntitlementsMode,
  managed: CapabilityProvider | null = null,
): CapabilityProvider {
  switch (mode) {
    case 'open':
      return createOpenCapabilities();
    case 'managed':
      if (managed === null)
        throw new Error('This server has nothing that decides ENTITLEMENTS_MODE=managed; use open');
      return managed;
  }
}

/** The trials among [names] that their first use begins (see CAPABILITY_SOURCES). */
export function notBegun(
  capabilities: Capability[],
  names: ReadonlySet<CapabilityName>,
): CapabilityName[] {
  return capabilities
    .filter(({ name, source, until }) => names.has(name) && source === 'trial' && until === null)
    .map(({ name }) => name);
}

/** The first of [needed] the account lacks, in the order of {@link CAPABILITY_NAMES}; null when none. */
export function firstMissing(
  capabilities: Capability[],
  needed: ReadonlySet<CapabilityName>,
): CapabilityName | null {
  for (const name of CAPABILITY_NAMES) {
    if (!needed.has(name)) continue;
    const granted = capabilities.find((capability) => capability.name === name)?.granted ?? false;
    if (!granted) return name;
  }
  return null;
}
