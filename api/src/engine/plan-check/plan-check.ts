import { weekCount, records, type JsonRecord } from '../plan/program-day.js';
import { isEmptyWeek, isLighterWeek, weekOfProgram, type CheckWeek } from './check-week.js';
import {
  CHECK_KINDS,
  isWorse,
  keyOf,
  onePerSubject,
  worstFirst,
  worstOf,
  finding,
  type CheckKind,
  type CheckStatus,
  type Finding,
} from './finding.js';
import { keyLiftFindings } from './key-lift-check.js';
import { BALANCES, balanceFindings, patternFindings, repMixFindings } from './pattern-checks.js';
import {
  deloadFindings,
  effortTargetFindings,
  progressionFindings,
  weekVolumeOf,
  type WeekVolume,
} from './program-checks.js';
import { sessionTimeFindings, sessionWorkloadFindings } from './session-checks.js';
import type { CheckSettings } from './standards.js';
import { tallyWeek, type CheckedExercises, type WeekTally } from './tally.js';
import {
  backToBackFindings,
  muscleFrequencyFindings,
  muscleVolumeFindings,
  sessionMuscleFindings,
} from './volume-checks.js';

/**
 * A plan graded against the lifter's goal: the app's plan check
 * (`app/lib/domain/analysis/plan_analysis.dart`), pinned by `fixtures/plan-check.json`.
 */

/** One week, or one session, checked. */
export interface WeekCheck {
  tally: WeekTally;
  /** Worst first, those on target among them. */
  findings: Finding[];
}

export interface PlanCheck {
  settings: CheckSettings;
  isProgram: boolean;
  /** Each week, first week first; one for a week of routines or a routine. */
  weeks: WeekCheck[];
  volumes: WeekVolume[];
  /** Over all weeks and the plan as a whole, worst first, those on target among them. */
  findings: Finding[];
  /** The index of the week to show first: the first one of usual training. */
  typicalWeek: number;
}

/**
 * The checks of `findings` with nothing to change: what a usual week has to have is not asked of
 * one that tests the maxima.
 */
const allOnTarget = (findings: readonly Finding[]): Finding[] =>
  [...new Set(findings.map((found) => found.kind))].map((kind) => finding({ kind }));

/** A session on its own gets only what one session can say. */
export function checkWeek(
  week: CheckWeek,
  exercises: CheckedExercises,
  settings: CheckSettings,
): WeekCheck {
  const tally = tallyWeek(week, exercises);
  if (isEmptyWeek(week)) return { tally, findings: [] };
  const session = [
    ...sessionMuscleFindings(tally, settings),
    ...sessionWorkloadFindings(tally, settings),
    ...sessionTimeFindings(tally, settings),
  ];
  if (week.isSession) return { tally, findings: worstFirst(session) };
  const usual = [
    ...keyLiftFindings(tally, settings),
    ...muscleFrequencyFindings(tally, settings),
    ...patternFindings(tally),
    ...BALANCES.flatMap((balance) => balanceFindings(tally, balance)),
    ...repMixFindings(tally, settings),
  ];
  return {
    tally,
    findings: worstFirst(
      onePerSubject([
        ...muscleVolumeFindings(tally, settings),
        ...(week.isTest ? allOnTarget(usual) : usual),
        ...backToBackFindings(tally),
        ...session,
      ]),
    ),
  };
}

interface Merged {
  worst: Finding;
  week: number;
  offIn: number[];
}

/**
 * One finding per check and subject over all weeks: the worst week's, with the weeks it is off
 * target in. A check on target in every week stays one finding.
 */
function mergeWeeks(weeks: readonly WeekCheck[]): Finding[] {
  const [only, ...more] = weeks;
  if (only === undefined || more.length === 0) return only?.findings ?? [];
  const merged = new Map<string, Merged>();
  for (const { tally, findings } of weeks) {
    const week = tally.week.weekNumber ?? 1;
    for (const found of findings) {
      const kept = merged.get(keyOf(found)) ?? { worst: found, week, offIn: [] };
      if (found.status !== 'onTarget') kept.offIn.push(week);
      if (isWorse(found.status, kept.worst.status)) {
        kept.worst = found;
        kept.week = week;
      }
      merged.set(keyOf(found), kept);
    }
  }
  const all = [...merged.values()];
  const offKinds = new Set(all.filter(({ offIn }) => offIn.length > 0).map((m) => m.worst.kind));
  return all.flatMap(({ worst, week, offIn }) => {
    if (offIn.length > 0) return [{ ...worst, weeks: offIn, week }];
    return offKinds.has(worst.kind) ? [] : [worst];
  });
}

const tracksEffort = (program: JsonRecord, setting: boolean): boolean =>
  program['effort'] === 'on' || (program['effort'] !== 'off' && setting);

/** Every week of a program, and the program as a whole on top. */
export function checkProgram(
  program: JsonRecord,
  exercises: CheckedExercises,
  settings: CheckSettings,
): PlanCheck {
  const weeks = Array.from({ length: weekCount(program) }, (_, index) =>
    checkWeek(weekOfProgram(program, index + 1), exercises, settings),
  );
  const tallies = weeks.map(({ tally }) => tally);
  const volumes = tallies.map(weekVolumeOf);
  const hasWeeks = records(program['weeks']).length > 0;
  return {
    ...{ settings, weeks, volumes },
    isProgram: true,
    findings: worstFirst([
      ...mergeWeeks(weeks),
      ...progressionFindings(program),
      ...(hasWeeks ? deloadFindings(volumes) : []),
      ...(tracksEffort(program, settings.tracksEffort)
        ? effortTargetFindings(program, tallies)
        : []),
    ]),
    typicalWeek: Math.max(
      0,
      weeks.findIndex(({ tally }) => !isLighterWeek(tally.week)),
    ),
  };
}

/** A week of routines, or one routine (`check-week.ts`). */
export function checkOwnWeek(
  week: CheckWeek,
  exercises: CheckedExercises,
  settings: CheckSettings,
): PlanCheck {
  const only = checkWeek(week, exercises, settings);
  return {
    settings,
    isProgram: false,
    weeks: [only],
    volumes: [weekVolumeOf(only.tally)],
    findings: only.findings,
    typicalWeek: 0,
  };
}

export const isEmptyCheck = ({ weeks }: PlanCheck): boolean =>
  weeks.every(({ tally }) => isEmptyWeek(tally.week));

/** How each check came out, the worst of its findings, in check order. */
export function statusesOf(findings: readonly Finding[]): Map<CheckKind, CheckStatus> {
  return new Map(
    CHECK_KINDS.flatMap((kind) => {
      const own = findings.filter((f) => f.kind === kind);
      return own.length === 0 ? [] : [[kind, worstOf(own.map((f) => f.status))] as const];
    }),
  );
}

/** The rows listed under each status: findings that want a change, and checks on target. */
export function countsOf(findings: readonly Finding[]): Record<CheckStatus, number> {
  const found = (status: CheckStatus) => findings.filter((f) => f.status === status).length;
  const onTarget = [...statusesOf(findings).values()].filter((each) => each === 'onTarget').length;
  return { onTarget, worthALook: found('worthALook'), holdingBack: found('holdingBack') };
}

/** The findings that want a change, worst first. */
export const issuesOf = (findings: readonly Finding[]): Finding[] =>
  findings.filter((f) => f.status !== 'onTarget');
