import type { PlanAudience, PlanLevel, PlanOffer, PlanType } from './plan-offer.js';

/**
 * What the lifter is looking for among the ready-made plans (`PlanFilter` of the app). Each part
 * that is set has to fit; within one part any of the values will do.
 */
export interface PlanFilter {
  /** Words of the name. */
  query?: string | undefined;
  types?: readonly PlanType[] | undefined;
  /** Training days a week. */
  days?: readonly number[] | undefined;
  levels?: readonly PlanLevel[] | undefined;
  /** A plan for everyone fits any choice; `all` asks for nothing. */
  audience?: PlanAudience | undefined;
}

const plain = (text: string): string =>
  text.toLowerCase().replace(/[‘’]/g, "'").replace(/\s+/g, ' ');

/** Whether the name has every word of the query, whatever the case and the apostrophes. */
export function nameMatches(name: string, query: string): boolean {
  const words = plain(query)
    .split(' ')
    .filter((word) => word !== '');
  const text = plain(name);
  return words.length > 0 && words.every((word) => text.includes(word));
}

/** 3 to 6 days a week is a plan for 3, 4, 5 and 6 days; a single routine is for none. */
const trains = ({ daysPerWeek }: PlanOffer, count: number): boolean =>
  daysPerWeek !== null && daysPerWeek.fewest <= count && count <= daysPerWeek.most;

const isAnyOf = <T>(asked: readonly T[], has: (value: T) => boolean): boolean =>
  asked.length === 0 || asked.some(has);

function matchesPlan(filter: PlanFilter, offer: PlanOffer): boolean {
  const { query = '', types = [], days = [], levels = [], audience = 'all' } = filter;
  const isLevelKnown = offer.levels.length > 0;
  return (
    (query.trim() === '' || nameMatches(offer.name, query)) &&
    isAnyOf(types, (type) => type === offer.type) &&
    isAnyOf(days, (count) => trains(offer, count)) &&
    (!isLevelKnown || isAnyOf(levels, (level) => offer.levels.includes(level))) &&
    (audience === 'all' || ['all', audience].includes(offer.audience))
  );
}

/**
 * What fits, in the order of `offers`. Asked for women or for men, the plans made for them come
 * first of each type.
 */
export function plansThatFit(filter: PlanFilter, offers: readonly PlanOffer[]): PlanOffer[] {
  const found = offers.filter((offer) => matchesPlan(filter, offer));
  if (filter.audience === undefined || filter.audience === 'all') return found;
  const isMadeForThem = (offer: PlanOffer) => offer.audience === filter.audience;
  return [...new Set(found.map((offer) => offer.type))].flatMap((type) => {
    const ofType = found.filter((offer) => offer.type === type);
    return [...ofType.filter(isMadeForThem), ...ofType.filter((offer) => !isMadeForThem(offer))];
  });
}
