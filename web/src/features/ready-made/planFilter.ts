import type { CatalogPlan } from '../../api/types';

export type PlanType = CatalogPlan['type'];
export type PlanLevel = CatalogPlan['levels'][number];
export type PlanAudience = Exclude<CatalogPlan['audience'], 'all'>;

/** One thing the list can be asked for, in the order the filters stand on the page. */
export type PlanCriterion = 'query' | 'type' | 'days' | 'level' | 'audience';

/** What the lifter looks for; the server decides what fits (`GET /v1/catalog/plans`). */
export interface PlanFilter {
  query: string;
  types: readonly PlanType[];
  /** Training days a week. */
  days: readonly number[];
  levels: readonly PlanLevel[];
  /** Null asks for nothing: a plan for women shows to everybody until this is set. */
  audience: PlanAudience | null;
}

export const NO_FILTER: PlanFilter = {
  query: '',
  types: [],
  days: [],
  levels: [],
  audience: null,
};

export const PLAN_TYPES: readonly PlanType[] = ['program', 'specialization', 'routines'];
export const PLAN_LEVELS: readonly PlanLevel[] = ['beginner', 'intermediate', 'advanced'];
export const PLAN_AUDIENCES: readonly PlanAudience[] = ['women', 'men'];
/** The days a week the plans come in. */
export const PLAN_DAYS: readonly number[] = [2, 3, 4, 5, 6];

const wordsOf = (params: URLSearchParams, name: string): string[] =>
  (params.get(name) ?? '').split(',');

/** The filter an address asks for; what it does not know in it is left out. */
export function filterOf(params: URLSearchParams): PlanFilter {
  const types = wordsOf(params, 'type');
  const levels = wordsOf(params, 'level');
  const days = wordsOf(params, 'days').map(Number);
  const audience = params.get('audience');
  return {
    query: (params.get('q') ?? '').trim(),
    types: PLAN_TYPES.filter((type) => types.includes(type)),
    days: [1, 2, 3, 4, 5, 6, 7].filter((count) => days.includes(count)),
    levels: PLAN_LEVELS.filter((level) => levels.includes(level)),
    audience: PLAN_AUDIENCES.find((who) => who === audience) ?? null,
  };
}

/** What the server and the address call each part, only the parts that are set. */
export function queryOf(filter: PlanFilter): Record<string, string> {
  const query = filter.query.trim();
  return {
    ...(query !== '' && { q: query }),
    ...(filter.types.length > 0 && { type: filter.types.join(',') }),
    ...(filter.days.length > 0 && { days: filter.days.join(',') }),
    ...(filter.levels.length > 0 && { level: filter.levels.join(',') }),
    ...(filter.audience !== null && { audience: filter.audience }),
  };
}

/** The filter as the end of an address: `?type=program&days=3,4`, or nothing. */
export function searchOf(filter: PlanFilter): string {
  const text = new URLSearchParams(queryOf(filter)).toString().replaceAll('%2C', ',');
  return text === '' ? '' : `?${text}`;
}

/** Which parts of the filter are set. */
export function criteriaOf(filter: PlanFilter): PlanCriterion[] {
  const isSet: Record<PlanCriterion, boolean> = {
    query: filter.query.trim() !== '',
    type: filter.types.length > 0,
    days: filter.days.length > 0,
    level: filter.levels.length > 0,
    audience: filter.audience !== null,
  };
  return (Object.keys(isSet) as PlanCriterion[]).filter((criterion) => isSet[criterion]);
}

const EMPTY: Record<PlanCriterion, Partial<PlanFilter>> = {
  query: { query: '' },
  type: { types: [] },
  days: { days: [] },
  level: { levels: [] },
  audience: { audience: null },
};

/** The same filter without what it asks about one thing. */
export const without = (filter: PlanFilter, criterion: PlanCriterion): PlanFilter => ({
  ...filter,
  ...EMPTY[criterion],
});

/** The values with one of them turned on, or off when it was on. */
export const toggled = <T>(values: readonly T[], value: T): T[] =>
  values.includes(value) ? values.filter((other) => other !== value) : [...values, value];

export interface Loosening {
  criterion: PlanCriterion;
  /** How many plans show once it is let go. */
  count: number;
}

/** What to let go of when nothing fits, the one that finds the most first (the app's rule). */
export const bestFirst = (loosenings: readonly Loosening[]): Loosening[] =>
  loosenings.filter(({ count }) => count > 0).sort((a, b) => b.count - a.count);
