import { keepPreviousData, useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { ExerciseProgress, RepLoads } from '../../../api/types';
import { useAuth } from '../../../auth/AuthProvider';
import { formatDay, formatNumber } from '../../../lib/format';
import { formatWeightOf, fromDisplayedWeight } from '../../../prefs/appPrefs';
import { usePreferences } from '../../../prefs/PreferencesProvider';
import { shownWeight } from '../../../stats/metrics';
import { dayOf } from '../../../stats/moment';
import { oneRepMaxOf, REP_CAP } from '../../../stats/oneRepMax';
import { workoutPath } from '../../../stats/opens';
import { TextField } from '../../../ui/Fields';
import { Section } from '../../../ui/Section';
import { bestForMax } from './repRows';
import { t } from '../../../text/text';

/** A typed number, with a comma or a point. */
const typed = (text: string) => (text.trim() === '' ? NaN : Number(text.trim().replace(',', '.')));

type Best = NonNullable<ReturnType<typeof bestForMax>>;

/** The highest estimate and the set it comes from, which opens its workout. */
function BestEstimate({ best }: { best: Best }) {
  const { weightUnit: unit } = usePreferences().prefs;
  const max = oneRepMaxOf(best.weight, best.set_reps);
  return (
    <p className="pt-3 text-sm tabular-nums">
      <span className="font-semibold">{max !== null && formatWeightOf(max, unit)}</span>{' '}
      <Link to={workoutPath(best.workout_id)} className="link">
        {t('from {weight} × {reps} · {day}', {
          weight: formatWeightOf(best.weight, unit),
          reps: best.set_reps,
          day: formatDay(dayOf(best.started_at)),
        })}
      </Link>
    </p>
  );
}

/** The estimated max of the exercise, and that of any weight and reps with the loads it means. */
export function OneRepMax({ data }: { data: ExerciseProgress }) {
  const best = bestForMax(data.rep_records);
  if (data.sessions.length === 0 || data.is_cardio || data.list_records) return null;
  return (
    <Section title={t('Estimated 1RM')}>
      {best ? (
        <BestEstimate best={best} />
      ) : (
        <p className="pt-3 text-sm text-mu">
          {t('No set of {repCap} reps or fewer yet.', { repCap: REP_CAP })}
        </p>
      )}
      <Calculator exerciseId={data.exercise_id} best={best} />
    </Section>
  );
}

function Calculator({ exerciseId, best }: { exerciseId: string; best: Best | undefined }) {
  const { weightUnit: unit } = usePreferences().prefs;
  const [weight, setWeight] = useState(
    best ? String(Math.round(shownWeight(best.weight, unit) * 10) / 10) : '',
  );
  const [reps, setReps] = useState(best ? String(best.set_reps) : '');
  const max = oneRepMaxOf(typed(weight), typed(reps));
  return (
    <div role="group" aria-label={t('1RM calculator')}>
      <div className="grid grid-cols-2 gap-3 pt-3">
        <TextField
          label={t('Weight ({unit})', { unit })}
          inputMode="decimal"
          value={weight}
          onChange={(event) => setWeight(event.target.value)}
        />
        <TextField
          label={t('Reps')}
          inputMode="numeric"
          value={reps}
          onChange={(event) => setReps(event.target.value)}
        />
      </div>
      <p className="mt-3 text-sm" aria-live="polite">
        {max === null ? (
          <span className="text-mu">
            {typed(reps) > REP_CAP
              ? t('No estimate above {repCap} reps.', { repCap: REP_CAP })
              : t('Needs a weight and 1 to {repCap} reps.', { repCap: REP_CAP })}
          </span>
        ) : (
          <>
            {t('1RM')}{' '}
            <span className="font-semibold tabular-nums">{`${formatNumber(max)} ${unit}`}</span>
          </>
        )}
      </p>
      {max !== null && <Loads exerciseId={exerciseId} max={max} />}
    </div>
  );
}

/** What to load for 1 to 12 reps with this max: what the gym, the plates and the step allow. */
function useLoads(exerciseId: string, max: number | null) {
  const { api, activeClient } = useAuth();
  const { weightUnit, weightStep } = usePreferences().prefs;
  const kilograms = max === null ? 0 : fromDisplayedWeight(max, weightUnit);
  return useQuery({
    queryKey: [
      ...['exercise-loads', activeClient?.userId ?? 'own', exerciseId],
      ...[kilograms, weightUnit, weightStep],
    ],
    queryFn: () =>
      api.get<RepLoads>(`/v1/exercises/${encodeURIComponent(exerciseId)}/loads`, {
        one_rep_max: kilograms,
      }),
    enabled: kilograms > 0,
    placeholderData: keepPreviousData,
  });
}

function Loads({ exerciseId, max }: { exerciseId: string; max: number }) {
  const { weightUnit: unit } = usePreferences().prefs;
  const { data, isError } = useLoads(exerciseId, max);
  if (isError) return <p className="mt-2 text-[13px] text-mu">{t('The loads did not load.')}</p>;
  return (
    <dl
      aria-label={t('Loads for 1 to 12 reps')}
      className="mt-2 grid min-h-[105px] grid-flow-col grid-cols-3 grid-rows-4 gap-x-5 border-t border-line pt-2 text-[13px] tabular-nums"
    >
      {data?.loads.map(({ reps, weight }) => (
        <div key={reps} className="flex justify-between py-0.5">
          <dt className="text-mu">{reps}×</dt>
          <dd>{formatWeightOf(weight, unit)}</dd>
        </div>
      ))}
    </dl>
  );
}
