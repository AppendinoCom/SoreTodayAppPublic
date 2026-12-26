import type { WeekKind } from '../engine/plan/week-kind.js';
import { NO_WEEK } from '../engine/tips/deload-week.js';
import {
  gridOf,
  nextLine,
  sheetTips,
  tipOfLine,
  tipRir,
  tipTrend,
  type SheetTipsInput,
} from '../engine/tips/sheet-tips.js';
import { tipSettingsOf } from '../engine/tips/tip-settings.js';
import type { ReadinessEase, SetTip } from '../engine/tips/tip.js';
import type { RuleStep } from '../engine/progression/rule-step.js';
import { percentMaxIdOf, percentMaxOf, plannedLoadOf } from '../engine/workout/percent-sheet.js';
import { countedSessions, previousValueOf } from '../engine/workout/previous-values.js';
import type { DoneSet, SheetExercise } from '../engine/workout/sheet-types.js';
import { buildWorkoutSheets } from '../engine/workout/sheet.js';

/** Reading and answering the shared cases of the weight tips (`fixtures/weight-tips.json`). */

export interface TipsCase {
  name: string;
  exercise: { name: string; equipment: string[] };
  slot: Record<string, unknown>;
  settings?: Record<string, unknown>;
  gym?: { equipment: string[]; weights?: unknown };
  sessions?: {
    ago: number;
    /** `x`, the exercise of the case, unless it is of another one. */
    exercise?: string;
    slot?: string;
    week?: WeekKind;
    ease?: string;
    sets: string[];
  }[];
  today?: string[];
  week?: { previousRir?: number; kind?: WeekKind; isKindSet?: boolean };
  /** Days before the tips are asked for. */
  lastTrained?: number;
  reset?: number;
  routineRule?: string;
  ease?: ReadinessEase;
  effort?: 'off';
  extra?: boolean;
  skipped?: boolean;
  expected: Record<string, unknown>;
}

const NOW = Date.parse('2026-12-23T18:00:00Z');
const HOUR = 60 * 60 * 1000;
const hoursAgo = (hours: number): number => NOW - Math.round(hours) * HOUR;
export const daysAgo = (days: number | undefined): string | null =>
  days === undefined ? null : new Date(hoursAgo(days * 24)).toISOString();

const SET = /^([a-zA-Z]+)(\d+) (-|[\d.]+)(?:x(\d+))?(?:@([\d.]+))?(?: (\d+)s)?$/;
const number = (text: string | undefined) => (text === undefined ? null : Number(text));

/** `working1 80x8@2` or `working0 - 45s` as a logged set. */
function logged(text: string, at: number): DoneSet {
  const [, type = '', index, weight, reps, rir, seconds] = SET.exec(text) ?? [];
  return {
    ...{ type, index: Number(index), weight: weight === '-' ? null : number(weight) },
    ...{ reps: number(reps), rir: number(rir), seconds: number(seconds) },
    ...{ weightText: null, meters: null, modifiedAt: null },
    loggedAt: new Date(at).toISOString(),
  };
}

const setsFrom = (texts: readonly string[] | undefined, start: number): DoneSet[] =>
  (texts ?? []).map((text, at) => logged(text, start + 5 * 60 * 1000 * (at + 1)));

function sheetOf(each: TipsCase): SheetExercise {
  const slot = { id: 'a', exercise: 'x', ...each.slot };
  const row = {
    ...{ exerciseId: 'x', slotId: 'a', skipped: each.skipped === true, completedAt: null },
    extraSets: each.extra === true ? { working: 1 } : null,
    removedSets: null,
    sets: setsFrom(each.today, hoursAgo(1)),
  };
  return buildWorkoutSheets([slot], [row], null).find((sheet) => sheet.exerciseId === 'x')!;
}

/** To four decimals: both sides say the same number the same way. */
const round = (value: number | null) => (value === null ? null : Math.round(value * 10000) / 10000);

const present = (values: Record<string, unknown>) =>
  Object.fromEntries(Object.entries(values).filter(([, value]) => value !== null));

/** A step of a progression rule as the fixtures write it. */
export const writtenStep = (step: RuleStep) =>
  present({
    ...{ rule: step.rule, outcome: step.outcome, weight: round(step.weight) },
    ...{ baseWeight: round(step.baseWeight), reps: step.repsMin, seconds: step.seconds },
    ...{ baseSeconds: step.baseSeconds, reached: step.reached },
    ...{ misses: step.misses, missLimit: step.missLimit },
  });

const written = (
  each: TipsCase,
  sheet: SheetExercise,
  line: SheetExercise['lines'][number],
  tip: SetTip,
) =>
  present({
    ...{ reason: tip.reason, trend: tipTrend(tip), weight: round(tip.weight) },
    reps: tip.repsMin === null && tip.repsMax === null ? null : [tip.repsMin, tip.repsMax],
    ...{ rir: tipRir(sheet, line, tip, each.effort !== 'off'), baseWeight: round(tip.baseWeight) },
    ...{ baseReps: tip.baseReps, repsOff: tip.repsOff, factor: round(tip.factor) },
    ...{ seconds: tip.seconds, orMore: tip.orMore || null },
    rule: tip.rule === null ? null : writtenStep(tip.rule),
    ...{ percent: tip.percent, oneRepMax: round(tip.oneRepMax) },
  });

/** The earlier sessions of an exercise of a case. */
export const sessionsOf = (each: Pick<TipsCase, 'sessions'>, exerciseId: string) =>
  (each.sessions ?? [])
    .filter(({ exercise = 'x' }) => exercise === exerciseId)
    .map((session) => ({
      at: new Date(hoursAgo(session.ago * 24)).toISOString(),
      slotId: session.slot ?? null,
      weekKind: session.week ?? 'normal',
      madeLighter: session.ease === 'lighter',
      sets: setsFrom(session.sets, hoursAgo(session.ago * 24)),
    }));

/** What the case is counted from, besides its sheet. */
function inputOf(each: TipsCase, sheet: SheetExercise): SheetTipsInput {
  const { exercise } = each;
  const maxId = percentMaxIdOf(sheet);
  const past = {
    sessions: maxId === null ? [] : sessionsOf(each, maxId),
    resetAt: maxId === 'x' ? daysAgo(each.reset) : null,
  };
  return {
    exercise,
    inputMode: (each.slot['input'] as string | undefined) ?? 'numeric',
    settings: tipSettingsOf(new Map(Object.entries(each.settings ?? {}))),
    gym:
      each.gym === undefined
        ? null
        : { equipment: each.gym.equipment, weights: each.gym.weights ?? null },
    sessions: sessionsOf(each, 'x'),
    ...{ resetAt: daysAgo(each.reset), lastTrainedAt: daysAgo(each.lastTrained), now: NOW },
    week:
      each.week === undefined
        ? NO_WEEK
        : { ...NO_WEEK, previousRir: null, ...each.week, isOutside: false },
    ...{ routineRule: each.routineRule, ease: each.ease ?? 'none' },
    max: percentMaxOf(exercise.equipment, past, new Date(NOW)),
    tracksEffort: each.effort !== 'off',
  };
}

/** What the plan itself puts in the empty fields of its sets: `[weight, reps]`. */
function plannedOf(sheet: SheetExercise, input: SheetTipsInput) {
  const by = { max: input.max, grid: gridOf(input) };
  const past = countedSessions(input.sessions, sheet.slotId, input.resetAt);
  const planned = sheet.lines.flatMap((line) => {
    const load = plannedLoadOf(line, by, previousValueOf(past, line, { byText: false }));
    return load === null
      ? []
      : [[`${line.type}${line.index}`, [round(load.weight), load.reps]] as const];
  });
  return planned.length === 0 ? null : Object.fromEntries(planned);
}

/** What the API says about a shared case, written as the fixture has it. */
export function sharedTipsAnswer(each: TipsCase): Record<string, unknown> {
  const sheet = sheetOf(each);
  const input = inputOf(each, sheet);
  const tips = sheetTips(sheet, input);
  const next = nextLine(sheet);
  return {
    lines: Object.fromEntries(
      sheet.lines.map((line) => {
        const tip = tipOfLine(tips, line);
        return [`${line.type}${line.index}`, tip === null ? null : written(each, sheet, line, tip)];
      }),
    ),
    ...present({ next: next === null ? null : `${next.type}${next.index}` }),
    ...present({ easyWeek: tips.easyWeek, deloadRir: tips.deloadRir, breakDays: tips.breakDays }),
    ...present({ planned: plannedOf(sheet, input) }),
  };
}
