import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { UTC_CALENDAR } from '../../engine/calendar/lifter-calendar.js';
import type { CardioActivity } from '../../engine/cardio/log.js';
import type { ModalityId } from '../../engine/cardio/modality.js';
import { prefsOf, type TrainingGoal } from '../../engine/cardio/prefs.js';
import {
  suggestAfterLifting,
  suggestCardio,
  suggestPlanned,
  type SessionSuggestion,
  type SuggestionContext,
} from '../../engine/cardio/suggestion.js';
import type { SessionType } from '../../engine/cardio/template.js';
import { cardioAdvice } from '../../engine/generator/cardio-advice.js';
import type { DoneCardio } from '../../engine/generator/today.js';
import type { PlanItem } from '../../engine/week-planner/item.js';

/** The cardio of today, the same cases as the app: the app is the reference. */

interface Done {
  ago: number;
  modality: ModalityId;
  minutes: number;
  meters?: number;
  hard?: boolean;
}
interface Asked {
  goal: TrainingGoal;
  focus?: string;
  prefs?: Record<string, unknown>;
  history: string;
  place: string;
  legs?: number;
  soon?: boolean;
}
interface SuggestionCase extends Asked {
  name: string;
  easyOnly?: boolean;
  forReadiness?: boolean;
  on?: ModalityId;
  planned?: { type: SessionType; modality: ModalityId; minutes: number };
  afterLifting?: boolean;
  expected: unknown;
}
interface AdviceCase {
  name: string;
  day?: string;
  lifted?: boolean;
  open?: 'cardio' | 'lifting';
  cardio?: unknown[];
  plannedToday?: number;
  cardioLeft?: number;
  afterLiftingDue?: boolean;
  lighter?: boolean;
  upcoming?: { day: string; kind: PlanItem['kind']; workoutId?: string }[];
  expected: Record<string, unknown> & {
    cardio: Record<'tiring' | 'covers' | 'session' | 'counts', boolean>[];
  };
}
interface Shared {
  now: string;
  places: Record<string, ModalityId[]>;
  histories: Record<string, Done[]>;
  suggestions: SuggestionCase[];
  sweep: (Asked & { expected: string })[];
  advice: AdviceCase[];
}

const shared = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-today.json', import.meta.url), 'utf8'),
) as Shared;
const now = new Date(`${shared.now}Z`);

function doneBefore({ ago, modality, minutes, meters = 0, hard = false }: Done): CardioActivity {
  const at = new Date(now.getTime() - ago * 86_400_000).toISOString();
  const [seconds, workoutId] = [minutes * 60, `w${ago}`];
  return {
    ...{ workoutId, exerciseId: modality, at, modality, seconds, meters, isHard: hard },
    efforts: meters >= 400 ? [{ meters, seconds, at, workoutId }] : [],
    ...{ heartRate: null, zoneSeconds: null, targetZone: null },
  };
}

const contextOf = ({ goal, focus, prefs, history, place, legs, soon }: Asked) =>
  ({
    ...{ now, calendar: UTC_CALENDAR, goal, legFreshness: legs ?? 1 },
    available: new Set(shared.places[place]),
    prefs: prefsOf({ ...prefs, ...(focus && { focus }) }, goal),
    history: (shared.histories[history] ?? []).map(doneBefore),
    legsNeededSoon: soon === true,
  }) satisfies SuggestionContext;

function suggested(asked: SuggestionCase): SessionSuggestion | null {
  const context = contextOf(asked);
  const { easyOnly = false, forReadiness = false, on = null } = asked;
  if (asked.afterLifting === true) return suggestAfterLifting(context);
  if (asked.planned !== undefined) return suggestPlanned(context, asked.planned, easyOnly);
  return suggestCardio(context, { easyOnly, forReadiness }, on);
}

const shown = (suggestion: SessionSuggestion | null) =>
  suggestion && {
    ...{ type: suggestion.type, modality: suggestion.modality, reason: suggestion.reason },
    segments: suggestion.segments,
    fiveK: suggestion.paces && Math.round(suggestion.paces.hard),
    ownPaces: suggestion.paces && suggestion.paces.isOwn,
  };

const line = ({ type, modality, reason, segments }: SessionSuggestion) =>
  [
    ...[type, modality, reason, segments.length],
    segments.reduce((sum, { seconds = 0 }) => sum + seconds, 0),
  ].join(' ');

describe('the cardio suggested for today, the same cases as the app', () => {
  it.each(shared.suggestions)('$name', (asked) => {
    expect(shown(suggested(asked))).toEqual(asked.expected);
  });

  it('has a session for every goal, focus, week and place', () => {
    const lines = shared.sweep.map((asked) => line(suggestCardio(contextOf(asked))));
    expect(lines).toEqual(shared.sweep.map(({ expected }) => expected));
  });
});

describe('whether cardio is still needed today, the same cases as the app', () => {
  it.each(shared.advice)('$name', (asked) => {
    const { expected, day = '2026-12-09', open, upcoming = [] } = asked;
    // What a session of the day counts as is pinned by the week planner's cases.
    const cardio = expected.cardio.map(({ tiring, covers, session, counts }) => ({
      ...{ isTiring: tiring, coversCardio: covers, isSession: session, countsAsCardio: counts },
    })) as DoneCardio[];
    const plans = upcoming.map((item): PlanItem => {
      const document = item.workoutId === undefined ? {} : { workoutId: item.workoutId };
      return { id: `p-${item.day}`, day: item.day, kind: item.kind, sort_order: 0, document };
    });
    const advice = cardioAdvice(
      {
        ...{ liftedIds: asked.lifted ? ['lift'] : [], cardio, trainedMuscles: new Set() },
        open: open === undefined ? null : { id: 'open', isCardio: open === 'cardio' },
      },
      {
        ...{ today: day, leftToday: asked.plannedToday ?? 0, upcoming: plans },
        ...{ sessionsLeft: asked.cardioLeft ?? 0, isLighter: asked.lighter === true },
        afterLiftingDue: asked.afterLiftingDue === true,
      },
    );
    expect({
      ...{ day: advice.day, why: advice.reason, continueId: advice.continueId },
      ...{ planned: advice.planned?.id ?? null, ...advice.easing, cardio: expected.cardio },
    }).toEqual(expected);
  });
});
