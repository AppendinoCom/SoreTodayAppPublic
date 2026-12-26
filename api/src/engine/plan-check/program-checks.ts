import { isRecord, programDays, records, type JsonRecord } from '../plan/program-day.js';
import type { WeekKind } from '../plan/week-kind.js';
import { progressionRuleOf } from '../progression/progression-rule.js';
import { sumBy } from '../stats/log.js';
import { finding, orOnTarget, type Finding } from './finding.js';
import { isMuscleWork, slotsOfWeek, type WeekTally } from './tally.js';

/** What only a whole program can say (`app/lib/domain/analysis/program_checks.dart`). */

/** The work sets of a program week, per seven days. */
export interface WeekVolume {
  weekNumber: number;
  kind: WeekKind;
  /** Whether it is there to test the maxima. */
  isTest: boolean;
  sets: number;
  /** The mean target RIR of its working sets; null when none has one. */
  averageRir: number | null;
}

const mean = (values: readonly number[]): number | null =>
  values.length === 0 ? null : sumBy(values, (value) => value) / values.length;

const isNumber = (value: unknown): value is number => typeof value === 'number';

export function weekVolumeOf(tally: WeekTally): WeekVolume {
  const working = slotsOfWeek(tally)
    .filter(isMuscleWork)
    .flatMap((slot) => slot.sets.filter((set) => set.type === 'working'));
  return {
    weekNumber: tally.week.weekNumber ?? 1,
    kind: tally.week.kind,
    isTest: tally.week.isTest,
    sets: sumBy(tally.days, (day) => day.workSets) * tally.perWeek,
    averageRir: mean(working.map((set) => set['rir']).filter(isNumber)),
  };
}

const hasRule = (holder: JsonRecord): boolean =>
  (progressionRuleOf(holder['progression']) ?? 'none') !== 'none';
const hasEntries = (value: unknown): boolean => isRecord(value) && Object.keys(value).length > 0;

/** Whether the plan asks for more over time: weeks that change it, or a rule of progression. */
export function progressionFindings(program: JsonRecord): Finding[] {
  const weeks = records(program['weeks']);
  const days = programDays(program);
  const slots = days.flatMap((day) => records(day['slots']));
  const progresses =
    weeks.some((week) => hasEntries(week['patches']) || hasEntries(week['order'])) ||
    slots.some((slot) => Array.isArray(slot['weeks'])) ||
    [...days, ...slots].some(hasRule);
  const said = { kind: 'progression', value: weeks.length } as const;
  if (progresses) return [finding(said)];
  const off = { status: 'worthALook', deviation: 'missing' } as const;
  return [finding({ ...said, ...off, fix: { kind: 'addProgression' } })];
}

/** A program this many weeks long or longer should have a lighter one, about this often. */
const DELOAD_DUE_WEEKS = 6;
const DELOAD_EVERY_WEEKS = 5;
/** A deload week with at most this share of a normal week's sets is lighter by them. */
const LIGHTER_SHARE = 0.9;
/** With this much more in reserve it is lighter by its effort. */
const EASIER_RIR = 0.25;

/** Lighter weeks in a long program, and whether they are lighter than the normal ones. */
export function deloadFindings(weeks: readonly WeekVolume[]): Finding[] {
  const normal = weeks.filter((week) => week.kind === 'normal' && !week.isTest);
  const deloads = weeks.filter((week) => week.kind === 'deload');
  const kind = 'deload';
  if (deloads.length === 0) {
    if (weeks.length < DELOAD_DUE_WEEKS) return [finding({ kind })];
    const off = { status: 'worthALook', deviation: 'missing' } as const;
    const fix = { kind: 'addDeloadWeek', everyWeeks: DELOAD_EVERY_WEEKS } as const;
    return [finding({ kind, ...off, value: weeks.length, fix })];
  }
  if (normal.length === 0) return [finding({ kind })];
  const usualSets = mean(normal.map((week) => week.sets)) ?? 0;
  const usualRir = mean(normal.map((week) => week.averageRir).filter(isNumber));
  const findings = deloads.flatMap(({ weekNumber, sets, averageRir }) => {
    const share = usualSets === 0 ? 0 : sets / usualSets;
    const isEasier = averageRir !== null && usualRir !== null && averageRir > usualRir + EASIER_RIR;
    if (share <= LIGHTER_SHARE || isEasier) return [];
    const off = { status: 'worthALook', deviation: 'high' } as const;
    const fix = { kind: 'lightenDeload', weekNumber } as const;
    return [finding({ kind, ...off, value: share, weeks: [weekNumber], fix })];
  });
  return orOnTarget(kind, findings);
}

/**
 * Whether a program of several weeks says anywhere how hard to go. A set without a target is never
 * a finding; weeks with none at all cannot say when to push and when to ease off.
 */
export function effortTargetFindings(program: JsonRecord, weeks: readonly WeekTally[]): Finding[] {
  const hasRir = weeks
    .flatMap(slotsOfWeek)
    .some((slot) => slot.sets.some((set) => set.type !== 'warmup' && isNumber(set['rir'])));
  const kind = 'effortTargets';
  if (hasRir || records(program['weeks']).length < 2)
    return [finding({ kind, value: hasRir ? 1 : 0 })];
  const off = { status: 'worthALook', deviation: 'missing' } as const;
  return [finding({ kind, ...off, fix: { kind: 'setEffortTargets' } })];
}
