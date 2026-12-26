import { Link } from 'react-router-dom';
import type { LastTime, Workout } from '../../api/types';
import type { PlanRow } from '../../planView/planDay';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { doneIn, lastTimeText, loggedIn, workoutOfDay } from '../../programs/dayLog';
import type { DayLog } from '../../programs/useDayLog';
import { workoutPath } from '../../stats/opens';
import { setsLine } from '../../stats/setText';
import { useUnits } from '../../stats/useStats';
import { Status } from '../../ui/Status';
import { t } from '../../text/text';

/** The workout the day was trained in: when, how much, and the way into it once it is finished. */
export function WorkoutOfDay({ workout }: { workout: Workout }) {
  const { title, facts } = workoutOfDay(workout);
  const isDone = workout.completed_at !== null;
  return (
    <p
      className="mb-5 flex flex-wrap items-baseline gap-x-3 gap-y-1 text-sm"
      data-testid="day-workout"
    >
      <Status tone={isDone ? 'ok' : 'warn'}>{title}</Status>
      <span className="tabular-nums text-mu">{facts}</span>
      {isDone && (
        <Link to={workoutPath(workout.id)} className="link">
          {t('View in history')}
        </Link>
      )}
    </p>
  );
}

/** The sets of the exercise logged that day; one that stood in for it is named. */
function LoggedSets({ row, workout }: { row: PlanRow; workout: Workout }) {
  const units = useUnits();
  const { nameOf } = useExerciseCatalog();
  const logged = loggedIn(workout, row.id);
  return (
    <span className="mt-0.5 block text-[13px]" data-testid="logged-sets">
      <Status tone={logged >= row.asked ? 'ok' : 'warn'}>
        {t('{logged}/{asked} sets logged', { logged, asked: row.asked })}
      </Status>
      {doneIn(workout, row.id).map(({ exercise_id: id, sets }) => (
        <span key={id} className="block tabular-nums">
          {id !== row.exercise.id && <span className="text-mu">{nameOf(id)}: </span>}
          {setsLine(sets, units)}
        </span>
      ))}
    </span>
  );
}

function LastTimeSets({ last }: { last: LastTime }) {
  const text = lastTimeText(last, useUnits());
  if (text === null) return null;
  return (
    <span className="mt-0.5 block text-[13px]" data-testid="last-time">
      <span className="text-mu">{text.when}</span>
      <span className="block tabular-nums">{text.sets}</span>
    </span>
  );
}

/** Under an exercise of the day: its sets once some are logged, till then those of the last time. */
export function RowLog({ row, log }: { row: PlanRow; log: DayLog }) {
  if (log.workout && loggedIn(log.workout, row.id) > 0)
    return <LoggedSets row={row} workout={log.workout} />;
  const last = log.lastTimes.get(row.exercise.id);
  return last ? <LastTimeSets last={last} /> : null;
}
