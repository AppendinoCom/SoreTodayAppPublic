import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/run-calendar.json' with { type: 'json' };
import { resolveProgramDay, weekCount, type JsonRecord } from '../plan/program-day.js';
import { runCalendar } from '../plan/run-calendar.js';
import { runProgress, type Position } from '../plan/run-position.js';
import { movesOfWeek } from '../plan/week-plan.js';
import { programCandidates, programDaysOfWeek, type ProgramWeek } from './candidates.js';
import { programDaysAhead } from './program-ahead.js';

/** The cases the app reads too; its results are the ones to meet. */

type Case = (typeof shared.cases)[number];

const positionOf = (at: string): Position => {
  const [week, dayId] = at.split('/');
  return { weekNumber: Number(week), dayId: dayId ?? '' };
};
const said = ({ weekNumber, dayId }: Position) => `${weekNumber}/${dayId}`;

function progressOf(program: JsonRecord, { done, skipped }: Case) {
  const workouts = done.map(({ at, on, ...rest }, index) => ({
    ...{ id: `done-${index}`, programId: 'p', cycle: 1, ...positionOf(at) },
    startedAt: `${on}T17:00:00.000Z`,
    completedAt: 'open' in rest ? null : `${on}T18:00:00.000Z`,
  }));
  const left = skipped.map((at) => ({ cycle: 1, ...positionOf(at) }));
  return runProgress(program, [], { programId: 'p', cycle: 1, pointer: null, skipped: left }, [
    ...workouts,
  ]);
}

function weekOf(json: Case) {
  const program = shared.programs[json.program as keyof typeof shared.programs] as JsonRecord;
  const { today } = json;
  const progress = progressOf(program, json);
  const dayOf = (moment: string) => moment.slice(0, 10);
  const calendar = runCalendar({ program, progress, today, dayOf });
  const moves = movesOfWeek(json.moves, today);
  const weekNumber = progress.next?.weekNumber ?? weekCount(program);
  const week: ProgramWeek = {
    ...{ programId: 'p', weekNumber, kind: 'normal', calendar, hasMoves: moves.length > 0 },
    open: progress.days.filter((d) => d.weekNumber === weekNumber && !progress.isCompleted(d)),
    dayOf: (day) => resolveProgramDay(program, day.weekNumber, day.dayId),
    scheduled: programDaysOfWeek(calendar, moves, today),
  };
  const ahead = programDaysAhead(
    { ...week, isOpen: progress.isOpen, isCycleDone: progress.next === null },
    { today, hasTrained: json.trained_today },
  );
  return { week, ahead };
}

describe('a program run on the calendar', () => {
  it.each(shared.cases)('$name', (json) => {
    const { week, ahead } = weekOf(json);
    expect({
      week: week.calendar.week,
      scheduled: Object.fromEntries(week.scheduled),
      ahead: Object.fromEntries([...ahead].map(([day, position]) => [day, said(position)])),
      candidates: programCandidates(week, () => []).map(({ plan, weekday }) => ({
        day: `${plan.weekNumber}/${plan.dayId}`,
        weekday,
      })),
    }).toEqual(json.expected);
  });
});
