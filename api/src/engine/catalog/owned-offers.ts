import type { PlanOffer } from './plan-offer.js';

/** What tells which ready-made plans the lifter has. */
export interface LifterPlans {
  /** Their programs with where the days of each say they come from. */
  programs: readonly { id: string; origins: readonly string[] }[];
  /** Where their routines say they come from. */
  routineOrigins: ReadonlySet<string>;
}

export interface Ownership {
  isOwned: boolean;
  /** The lifter's program made of it; null for routines. */
  programId: string | null;
}

/**
 * Whether the lifter has a plan already (`ownedOffers` of the app). A program is known by its id.
 * Everything else is added as a copy with ids of its own, so there the routines say where they
 * come from: a folder counts as long as one of its routines is left, a starter program as long as
 * one of its days is.
 */
export function ownershipOf(
  offer: PlanOffer,
  { programs, routineOrigins }: LifterPlans,
): Ownership {
  if (offer.form === 'folder' || offer.form === 'starter_routine')
    return { isOwned: routineOrigins.has(offer.id), programId: null };
  const ids = [offer.id, ...offer.formerIds];
  const own = programs.find(({ id, origins }) =>
    offer.form === 'program' ? ids.includes(id) : origins.includes(offer.id),
  );
  return { isOwned: own !== undefined, programId: own?.id ?? null };
}
