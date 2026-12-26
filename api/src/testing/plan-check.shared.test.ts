import { describe, expect, it } from 'vitest';
import shared from '../../../fixtures/plan-check.json' with { type: 'json' };
import { sessionOf, weekOfRoutines } from '../engine/plan-check/check-week.js';
import { worstOf, type Band, type Finding } from '../engine/plan-check/finding.js';
import { countsText, wordsOf, type CheckWords } from '../engine/plan-check/finding-text.js';
import {
  BALANCES,
  balanceSets,
  patternSets,
  repMixOf,
} from '../engine/plan-check/pattern-checks.js';
import {
  checkOwnWeek,
  checkProgram,
  issuesOf,
  statusesOf,
  type PlanCheck,
  type WeekCheck,
} from '../engine/plan-check/plan-check.js';
import {
  planStandardFor,
  weeklyBandOf,
  type CheckSettings,
} from '../engine/plan-check/standards.js';
import {
  musclesOfWeek,
  slotsOfWeek,
  unclassified,
  weeklySets,
  type CheckedExercise,
} from '../engine/plan-check/tally.js';
import { records, type JsonRecord } from '../engine/plan/program-day.js';
import { aimOf } from '../engine/stats/muscle-load.js';

/** The cases the app is held to too (`app/test/features/program/plan_check_shared_test.dart`). */

interface Case {
  name: string;
  settings: { goal: string; level: string; sessionMinutes?: number; tracksEffort?: boolean };
  program?: JsonRecord & { days: string[] };
  week?: Record<string, string>;
  routine?: string;
  expected: unknown;
}

const exercises = new Map(
  records(shared.exercises).map((json) => {
    const exercise = {
      id: json['id'],
      name: json['name'],
      primary_muscles: json['muscles'],
      secondary_muscles: json['secondaryMuscles'] ?? [],
      equipment: json['equipment'],
      input_mode: json['input'] ?? null,
      source: 'program',
    } as CheckedExercise;
    return [exercise.id, exercise] as const;
  }),
);

const routines = new Map(
  records(shared.routines).map((routine) => [String(routine['id']), routine]),
);
const routineOf = (id: string): JsonRecord => routines.get(id) ?? {};

const settingsOf = ({ settings }: Case): CheckSettings => ({
  ...aimOf(settings),
  sessionMinutes: settings.sessionMinutes ?? null,
  tracksEffort: settings.tracksEffort ?? true,
});

function checkOf(json: Case): PlanCheck {
  const settings = settingsOf(json);
  if (json.program !== undefined) {
    const days = json.program.days.map(routineOf);
    return checkProgram({ ...json.program, days }, exercises, settings);
  }
  const week =
    json.week === undefined
      ? sessionOf(routineOf(json.routine ?? ''))
      : weekOfRoutines(
          new Map(Object.entries(json.week).map(([day, id]) => [Number(day), routineOf(id)])),
        );
  return checkOwnWeek(week, exercises, settings);
}

/** Rounded, as the two languages add the shares up in their own order. */
const rounded = (value: number): number => Math.round(value * 1000) / 1000;
const maybe = (value: number | null): number | null => (value === null ? null : rounded(value));
const bandOf = ({ min, max }: Band) => [maybe(min), maybe(max)];

const withoutNulls = (json: JsonRecord): JsonRecord =>
  Object.fromEntries(Object.entries(json).filter(([, value]) => value !== null));

function findingOf(f: Finding, words: CheckWords): JsonRecord {
  return withoutNulls({
    check: f.kind,
    status: f.status,
    deviation: f.deviation,
    ...words.describe(f),
    weeks: words.weeks(f),
    muscle: f.muscle,
    day: f.dayId,
    otherDay: f.otherDayId,
    value: rounded(f.value),
    secondValue: maybe(f.secondValue),
    target: f.target === null ? null : bandOf(f.target),
    week: f.week,
    causes: f.causes.length === 0 ? null : f.causes.map((c) => `${c.slotId} ${rounded(c.sets)}`),
  });
}

function shownWeek({ tally }: WeekCheck) {
  const { heavy, moderate, light } = repMixOf(slotsOfWeek(tally));
  const [pushPull, quadHinge] = BALANCES.map((balance) => {
    const { first, second } = balanceSets(tally, balance);
    return [rounded(first), rounded(second)];
  });
  return {
    muscles: Object.fromEntries(
      musclesOfWeek(tally).map((muscle) => [muscle, rounded(weeklySets(tally, muscle))]),
    ),
    patterns: Object.fromEntries(
      patternSets(tally).map(({ pattern, sets }) => [pattern, rounded(sets)]),
    ),
    pushPull,
    quadHinge,
    reps: [heavy, moderate, light],
    days: tally.days.map(
      ({ day, workSets, minutes }) =>
        `${day.id} ${day.position}: ${rounded(workSets)} sets, ${minutes} min`,
    ),
    notClassified: unclassified(tally).map((slot) => slot.exerciseId),
  };
}

function planCheckOf(json: Case) {
  const check = checkOf(json);
  const words = wordsOf(check, (id) => exercises.get(id)?.name ?? id);
  const statuses = [...statusesOf(check.findings)];
  const shown = check.weeks[check.typicalWeek];
  return {
    counts: countsText(check.findings),
    findings: issuesOf(check.findings).map((f) => findingOf(f, words)),
    onTarget: statuses.filter(([, status]) => status === 'onTarget').map(([kind]) => kind),
    weeks: check.isProgram
      ? check.volumes.map(({ weekNumber, kind, sets }, index) => {
          const worst = worstOf((check.weeks[index]?.findings ?? []).map((f) => f.status));
          return `${weekNumber} ${kind}: ${rounded(sets)} sets, ${worst}`;
        })
      : [],
    shown: shown === undefined ? null : shownWeek(shown),
  };
}

describe('what a goal and a level ask of a plan', () => {
  it.each(shared.standards.map((json) => [`${json.goal}, ${json.level}`, json] as const))(
    '%s',
    (_name, json) => {
      const aim = aimOf(json);
      const standard = planStandardFor(aim);
      expect({
        goal: aim.goal,
        level: aim.level,
        bigMuscle: bandOf(weeklyBandOf('Chest', aim)),
        smallMuscle: bandOf(weeklyBandOf('Biceps', aim)),
        holdsBackBelow: standard.holdsBackBelow,
        daysPerMuscle: standard.minDaysPerMuscle,
        muscleInSession: standard.sessionMuscleCap,
        setsInSession: standard.sessionWorkSets,
        mainLifts: standard.keyLifts && [standard.keyLifts.sets, standard.keyLifts.days],
        heavyShare: [standard.minHeavyShare, standard.maxHeavyShare],
      }).toEqual(json);
    },
  );
});

describe('the check of a plan', () => {
  it.each((shared.cases as unknown as Case[]).map((json) => [json.name, json] as const))(
    '%s',
    (_name, json) => {
      expect(planCheckOf(json)).toEqual(json.expected);
    },
  );
});
