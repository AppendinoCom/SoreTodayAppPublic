import type { ProgramSummary, RunDays } from '../../api/types';
import { runName, weekName, type PlanUnit } from '../../editor/planUnit';
import { formatPastDay } from '../../lib/format';
import { t } from '../../text/text';

/** The name of the day up next, else its place among the training days of its week. */
function nextDayName(days: RunDays): string {
  const next = days.next;
  if (!next) return '';
  if (next.day_name) return next.day_name;
  const week = days.weeks.find((w) => w.week_number === next.week_number);
  const training = (week?.days ?? []).filter((d) => d.status !== 'rest');
  return t('Day {number}', {
    number: training.findIndex((d) => d.day_id === next.day_id) + 1,
  });
}

/**
 * Where the run stands, in the app's words: "Week 6 · Day 4: Arms/Delts", "Paused", "Not started".
 * A program of cycles longer than a week says its cycle, and counts its runs beside it.
 * A running program says the day up next from its days (skips included); "Cycle done" only once
 * no day is left. Before its days arrive it says the cycle alone.
 */
export function runLabel(
  program: ProgramSummary,
  days: RunDays | undefined,
  unit: PlanUnit = 'Week',
): string {
  const run = program.run;
  if (!run) return t('Not started');
  if (run.paused_at) return t('Paused');
  if (!run.is_active) return t('Not running');
  if (!days) return runName(unit, run.cycle);
  if (days.starts_on) return t('Starts {day}', { day: formatPastDay(days.starts_on) });
  const next = days.next;
  if (!next) return unit === 'Cycle' ? t('Run done') : t('Cycle done');
  const through = days.cycle > 1 ? `${runName(unit, days.cycle)} · ` : '';
  return `${through}${weekName(unit, next.week_number)} · ${nextDayName(days)}`;
}
