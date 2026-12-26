import type { SmartWish } from '../../api/types';
import { isFocus, type SmartFocus } from '../../smart/smartPath';
import { t } from '../../text/text';

/** What the lifter asks of the workout; the address of the page keeps it. */
export interface Asked {
  /** What it trains: a day of the split, muscles by hand, or what the app recommends. */
  choice: SmartFocus | 'muscles' | 'auto';
  muscles: string[];
  /** Null for the usual length. */
  minutes: number | null;
  shuffles: number;
  planAsUsual: boolean;
  againToday: boolean;
  /** The item of the weekly plan it is made for. */
  item: string | null;
}

/** The muscles that can be picked by hand, as the library writes them, in the app's order. */
export const PICKABLE_MUSCLES = [
  'Chest',
  'Lats',
  'Mid Back',
  'Traps',
  'Shoulders',
  'Side Delts',
  'Rear Delts',
  'Biceps',
  'Triceps',
  'Forearms',
  'Abs',
  'Lower Back',
  'Glutes',
  'Quads',
  'Hamstrings',
  'Calves',
] as const;

/** Their names as shown. */
export const MUSCLE_LABEL: Record<(typeof PICKABLE_MUSCLES)[number], string> = {
  Chest: t('Chest'),
  Lats: t('Lats'),
  'Mid Back': t('Mid Back'),
  Traps: t('Traps'),
  Shoulders: t('Shoulders'),
  'Side Delts': t('Side Delts'),
  'Rear Delts': t('Rear Delts'),
  Biceps: t('Biceps'),
  Triceps: t('Triceps'),
  Forearms: t('Forearms'),
  Abs: t('Abs'),
  'Lower Back': t('Lower Back'),
  Glutes: t('Glutes'),
  Quads: t('Quads'),
  Hamstrings: t('Hamstrings'),
  Calves: t('Calves'),
};

const wholeOf = (value: string | null): number | null =>
  value !== null && /^\d{1,4}$/.test(value) ? Number(value) : null;

export function readAsked(params: URLSearchParams): Asked {
  const focus = params.get('focus');
  const picked = (params.get('muscles') ?? '').split(',');
  return {
    choice: focus === 'muscles' || isFocus(focus) ? focus : 'auto',
    muscles: PICKABLE_MUSCLES.filter((muscle) => picked.includes(muscle)),
    minutes: wholeOf(params.get('minutes')) || null,
    shuffles: wholeOf(params.get('shuffle')) ?? 0,
    planAsUsual: params.get('usual') === '1',
    againToday: params.get('again') === '1',
    item: params.get('item'),
  };
}

/** The address of what is asked; what goes without saying is left out. */
export function askedParams(asked: Asked): Record<string, string> {
  const { choice, muscles, minutes, shuffles, planAsUsual, againToday, item } = asked;
  return {
    ...(choice !== 'auto' && { focus: choice }),
    ...(choice === 'muscles' && muscles.length > 0 && { muscles: muscles.join(',') }),
    ...(minutes !== null && { minutes: String(minutes) }),
    ...(shuffles > 0 && { shuffle: String(shuffles) }),
    ...(planAsUsual && { usual: '1' }),
    ...(againToday && { again: '1' }),
    ...(item !== null && { item }),
  };
}

/** The wish as the API takes it. Muscles by hand with none picked yet are what it recommends. */
export function wishOf(asked: Asked, today: string): SmartWish {
  const { choice, muscles, minutes, shuffles, planAsUsual, againToday } = asked;
  return {
    today,
    ...(choice !== 'auto' && choice !== 'muscles' && { focus: choice }),
    ...(choice === 'muscles' && muscles.length > 0 && { muscles }),
    ...(minutes !== null && { minutes }),
    ...(shuffles > 0 && { shuffles }),
    ...(planAsUsual && { plan_as_usual: true }),
    ...(againToday && { again_today: true }),
  };
}
