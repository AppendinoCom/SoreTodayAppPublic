import { Check } from 'lucide-react';
import { useState } from 'react';
import type { ExerciseProgress, ExerciseSession } from '../../../api/types';
import { formatDay } from '../../../lib/format';
import { dayOf } from '../../../stats/moment';
import { isWarmup, setsLine } from '../../../stats/setText';
import { useUnits } from '../../../stats/useStats';
import { Modal } from '../../../ui/Overlay';
import { Section } from '../../../ui/Section';
import { useExercise, useExerciseWrites } from '../../../catalog/useExercise';
import { referenceStart } from './reference';
import { t } from '../../../text/text';

const dayText = (iso: string) => formatDay(dayOf(iso));

/** The workouts of the exercise, the latest first; the picked one starts the counting. */
function PickWorkout({
  sessions,
  current,
  onPick,
  onClose,
}: {
  sessions: readonly ExerciseSession[];
  current: ExerciseSession | null;
  onPick: (session: ExerciseSession) => void;
  onClose: () => void;
}) {
  const units = useUnits();
  return (
    <Modal
      open
      title={t('Count from which workout?')}
      subtitle={t('This workout and the ones after it count; earlier ones are ignored.')}
      onClose={onClose}
    >
      <ul className="divide-y divide-divider">
        {sessions.map((session) => (
          <li key={session.workout_id}>
            <button
              type="button"
              className="flex w-full items-center gap-3 px-1 py-2 text-left text-sm hover:bg-hover"
              onClick={() => onPick(session)}
            >
              <span className="min-w-0 flex-1">
                <span className="block font-medium">{dayText(session.started_at)}</span>
                <span className="block truncate text-xs tabular-nums text-mu">
                  {setsLine(
                    session.sets.filter((set) => !isWarmup(set)),
                    units,
                  )}
                </span>
              </span>
              {session === current && (
                <span className="flex shrink-0 items-center gap-1 text-xs text-mu">
                  <Check size={14} aria-hidden /> {t('Counts from here')}
                </span>
              )}
            </button>
          </li>
        ))}
      </ul>
    </Modal>
  );
}

/** Which workouts the tips and the values in empty sets of an exercise are counted from. */
export function ProgressReference({ data }: { data: ExerciseProgress }) {
  const id = data.exercise_id;
  const from = useExercise(id).data?.counts_from;
  const { reference } = useExerciseWrites(id);
  const [picking, setPicking] = useState(false);
  if (data.is_cardio || data.sessions.length === 0 || from === undefined) return null;
  const start = from === null ? null : referenceStart(data.sessions, from);
  return (
    <Section title={t('Progress reference')}>
      <p className="pt-3 text-sm">
        {from === null
          ? t('All your workouts count for the tips and the values shown in empty sets.')
          : t(
              'Counts from the workout of {day}. Earlier workouts are left out of the tips and the values shown in empty sets; they stay in the history.',
              { day: dayText(start?.started_at ?? from) },
            )}
      </p>
      <div className="mt-2.5 flex flex-wrap gap-2">
        <button
          type="button"
          className="btn btn-secondary btn-sm"
          disabled={reference.isPending}
          onClick={() => setPicking(true)}
        >
          {from === null ? t('Choose workout') : t('Move')}
        </button>
        {from !== null && (
          <button
            type="button"
            className="btn btn-ghost btn-sm"
            disabled={reference.isPending}
            onClick={() => reference.mutate(null)}
          >
            {t('Count all')}
          </button>
        )}
      </div>
      {picking && (
        <PickWorkout
          sessions={data.sessions}
          current={start}
          onPick={(session) => {
            setPicking(false);
            reference.mutate(session.started_at);
          }}
          onClose={() => setPicking(false)}
        />
      )}
    </Section>
  );
}
