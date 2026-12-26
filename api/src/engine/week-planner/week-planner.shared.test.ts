import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/week-planner.json' with { type: 'json' };
import { UTC_CALENDAR } from '../calendar/lifter-calendar.js';
import { availableModalities } from '../cardio/choice.js';
import type { CardioActivity } from '../cardio/log.js';
import type { ModalityId } from '../cardio/modality.js';
import { prefsOf } from '../cardio/prefs.js';
import type { WeekKind } from '../plan/week-kind.js';
import type { Region } from '../stats/muscles.js';
import type { DoneDay, Freshness } from './board.js';
import { plannerProfile, smartCandidates } from './candidates.js';
import { cardioBudget } from './cardio-budget.js';
import { addItem, moveItem, removeItem, swapDays, withRestDays } from './edits.js';
import { isFixed, type Focus, type PlanItem, type PlanReason } from './item.js';
import { planWeek, type StrengthCandidate } from './plan-week.js';
import { loadOfFocus } from './strength-load.js';

/** The cases the app reads too; its results are the ones to meet. */

type PlanCase = (typeof shared.plans)[number];

const itemsOf = (items: readonly unknown[]): PlanItem[] => items as PlanItem[];

/** An item as the cases write it: the lifter's own without its document. */
const written = ({ document, ...item }: PlanItem) =>
  isFixed({ document, ...item }) ? item : { ...item, document };

const freshIn =
  (regions: Partial<Record<Region, number>>): Freshness =>
  (region) =>
    regions[region] ?? 1;

const historyOf = ({ history }: PlanCase): CardioActivity[] =>
  history.map(({ at, modality, minutes, hard }) => ({
    workoutId: at,
    exerciseId: 'before',
    at: `${at}Z`,
    modality: modality as ModalityId,
    seconds: minutes * 60,
    meters: 0,
    isHard: hard,
    efforts: [],
    heartRate: null,
    zoneSeconds: null,
    targetZone: null,
  }));

const doneOf = ({ done }: PlanCase): DoneDay[] =>
  done.map(({ day, focus, cardio, hard }) => ({
    day,
    strength: focus === null ? null : loadOfFocus(focus as Focus),
    cardioCount: cardio,
    hardCardio: hard,
  }));

function strengthOf(json: PlanCase, doneDays: number): StrengthCandidate[] {
  if (typeof json.strength === 'string')
    return smartCandidates(plannerProfile(json.profile), doneDays);
  return json.strength.map(({ focus, minutes, title, reason, weekday, ...more }) => {
    const load = loadOfFocus(focus as Focus);
    return {
      plan: {
        source: 'program',
        focus: focus as Focus,
        ...('easy' in more ? { easyWeek: more.easy as 'deload' } : {}),
        ...(load.legHeavy ? { legHeavy: true } : {}),
      },
      load,
      minutes,
      reason: reason as PlanReason,
      title,
      weekday,
    };
  });
}

function planOf(json: PlanCase): PlanItem[] {
  const { today, rest_days: minRestDays } = json;
  const { goal } = plannerProfile(json.profile);
  const done = doneOf(json);
  const fixed = itemsOf(json.own);
  return planWeek({
    today,
    minRestDays,
    done,
    fixed,
    now: freshIn(json.fresh),
    forecast: new Map(
      Object.entries(json.forecast).map(([day, regions]) => [day, freshIn(regions)]),
    ),
    strength: strengthOf(json, done.filter(({ strength }) => strength !== null).length),
    cardio: cardioBudget({
      prefs: prefsOf(json.cardio, goal),
      goal,
      history: historyOf(json),
      now: new Date(`${today}T12:00:00Z`),
      today,
      calendar: UTC_CALENDAR,
      available: availableModalities(json.gym),
      weekKind: json.week_kind as WeekKind,
    }),
  });
}

interface Change {
  move?: string;
  to?: string;
  swap?: string[];
  remove?: string;
  add?: unknown;
}

function changed(
  week: PlanItem[],
  { move, to = '', swap, remove, add }: Change,
  today: string,
): PlanItem[] {
  if (move !== undefined) return moveItem(week, move, to, today);
  if (swap !== undefined) return swapDays(week, swap[0] ?? '', swap[1] ?? '', today);
  if (remove !== undefined) return removeItem(week, remove);
  return addItem(week, add as PlanItem);
}

describe('the week planner', () => {
  it.each(shared.plans)('$name', (json) => {
    expect(planOf(json).map(written)).toEqual(json.expected);
  });

  it.each(shared.edits)('$name', ({ today, week, busy, change, expected }) => {
    const before = itemsOf(shared.weeks[week as keyof typeof shared.weeks]);
    const after = withRestDays(changed(before, change, today), today, new Set(busy), (day) => ({
      id: `rest-${day}`,
      day,
      kind: 'rest',
      sort_order: 0,
      document: { reason: 'restDay' },
    }));
    expect(after.map(written)).toEqual(expected);
  });
});
