import { lowerRunName, lowerUnit, type PlanUnit } from '../editor/planUnit';
import { t } from '../text/text';

/** What the app asks before a program is run again, started over or left for another one. */
export interface RunQuestion {
  title: string;
  body: string;
  confirm: string;
}

export const nextCycleQuestion = (unit: PlanUnit, cycle: number): RunQuestion => ({
  title: t('Start {run}?', { run: lowerRunName(unit, cycle + 1) }),
  body: t(
    'The program starts again from {word, select, cycle{cycle} other{week}} 1. Everything you logged in {run} stays in your history.',
    { word: lowerUnit(unit), run: lowerRunName(unit, cycle) },
  ),
  confirm: t('Start'),
});

export function restartQuestion(unit: PlanUnit, cycle: number, logged: number): RunQuestion {
  const gone = t(
    '{logged, plural, one{The {logged} workout of this {unit, select, Cycle{run} other{cycle}} is deleted with every set logged in it.} other{All {logged} workouts of this {unit, select, Cycle{run} other{cycle}} are deleted with every set logged in them.}}',
    { logged, unit },
  );
  const stays = t(
    'Other {unit, select, Cycle{runs} other{cycles}} and your notes stay. This cannot be undone.',
    { unit },
  );
  return {
    title: t('Restart {run}?', { run: lowerRunName(unit, cycle) }),
    body: `${gone} ${stays}`,
    confirm: t('Delete and restart'),
  };
}

export const switchQuestion = (program: string, current: string | null): RunQuestion => ({
  title:
    current === null ? t('Use {program}?', { program }) : t('Switch to {program}?', { program }),
  body:
    current === null
      ? t('It becomes the program you follow.')
      : t('{current} keeps its cycle and its log, so you can switch back any time.', { current }),
  confirm: current === null ? t('Start') : t('Switch'),
});
