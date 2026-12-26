import { Link } from 'react-router-dom';
import { isUnreachable } from '../../../api/client';
import type { ExerciseProgress, LiveExercise } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { formatWeightOf } from '../../../prefs/appPrefs';
import { dayOf } from '../../../stats/moment';
import { isWarmup, setRuns } from '../../../stats/setText';
import { useStats, useUnits } from '../../../stats/useStats';
import { Section } from '../../../ui/Section';
import { ErrorState, Spinner } from '../../../ui/States';
import { t } from '../../../text/text';

const SHOWN = 6;

function SessionList({ sessions }: { sessions: ExerciseProgress['sessions'] }) {
  const units = useUnits();
  return (
    <ol className="divide-y divide-line">
      {sessions.map((session) => (
        <li key={session.workout_id} className="py-2 text-[13px]">
          <p className="flex items-baseline justify-between gap-3">
            <span className="font-medium">{formatDay(dayOf(session.started_at))}</span>
            {session.best_one_rep_max !== null && (
              <span className="shrink-0 tabular-nums text-mu">
                {t('1RM {weight}', {
                  weight: formatWeightOf(session.best_one_rep_max, units.weight),
                })}
              </span>
            )}
          </p>
          <p className="mt-0.5 flex flex-wrap gap-x-4 tabular-nums">
            {setRuns(session.sets, units).map((run, index) => (
              <span key={index} className={isWarmup(run) ? 'text-li' : undefined}>
                {run.text}
              </span>
            ))}
          </p>
        </li>
      ))}
    </ol>
  );
}

/** The last times the exercise was trained, set by set, without leaving the workout. */
export function PastSessions({
  exercise,
  workoutId,
  named = true,
}: {
  exercise: Pick<LiveExercise, 'exercise_id' | 'name'>;
  workoutId: string;
  /** Off where the name of the exercise stands above already. */
  named?: boolean;
}) {
  const path = `/v1/stats/exercises/${encodeURIComponent(exercise.exercise_id)}`;
  const query = useStats<ExerciseProgress>(path);
  const past = (query.data?.sessions ?? []).filter((session) => session.workout_id !== workoutId);
  return (
    <Section title={t('History')} meta={named ? exercise.name : undefined}>
      {query.isPending ? (
        <Spinner className="my-3" />
      ) : query.isError ? (
        isUnreachable(query.error) ? (
          // The page says it waits for a connection already.
          <p className="py-3 text-[13px] text-mu">{t('Not available without a connection.')}</p>
        ) : (
          <ErrorState error={query.error} onRetry={() => void query.refetch()} />
        )
      ) : past.length === 0 ? (
        <p className="py-3 text-[13px] text-mu">{t('Not trained before.')}</p>
      ) : (
        <>
          <SessionList sessions={past.slice(0, SHOWN)} />
          <Link
            to={`/progress/exercises/${encodeURIComponent(exercise.exercise_id)}`}
            className="link mt-1 inline-block text-[13px]"
          >
            {past.length > SHOWN
              ? t('{count, plural, one{All {count} sessions} other{All {count} sessions}}', {
                  count: past.length,
                })
              : t('Open exercise')}
          </Link>
        </>
      )}
    </Section>
  );
}
