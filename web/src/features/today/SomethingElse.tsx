import { useQuery } from '@tanstack/react-query';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { Routine, TodayPlan } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { todayString } from '../../lib/format';
import { StartButton } from '../../live/start/StartButton';
import { useStart } from '../../live/start/startContext';
import type { StartRequest } from '../../live/start/startRequest';
import { useRunDays } from '../../programs/runDays';
import { isWaiting } from '../../programs/runWaits';
import { CARDIO_PATH, SMART_PATH } from '../../smart/smartPath';
import { Modal } from '../../ui/Overlay';
import { otherDaysOf, type OtherDay } from './otherDays';
import { countOfExercises } from '../../text/counts';
import { routineText } from '../../text/planTexts';
import { t } from '../../text/text';

/** From here on a list of routines is searched, not read. */
const SEARCHED = 8;

function ChoiceRow({
  title,
  note,
  start,
  onStart,
}: {
  title: string;
  note: string;
  start: StartRequest | null;
  onStart: () => void;
}) {
  return (
    <li className="flex min-h-11 items-center justify-between gap-3 border-b border-line py-1.5 text-[13.5px]">
      <p className="min-w-0 [overflow-wrap:anywhere]">
        <span className="font-medium">{title}</span>
        <span className="text-mu"> · {note}</span>
      </p>
      {start && (
        <StartButton
          request={start}
          label={t('Start')}
          className="btn btn-secondary btn-sm"
          onStart={onStart}
        />
      )}
    </li>
  );
}

const HEAD = 'border-b border-line pb-1 text-xs text-mu';

function DaysOfWeek({ days, onStart }: { days: readonly OtherDay[]; onStart: () => void }) {
  if (days.length === 0) return null;
  return (
    <section className="mb-6">
      <h3 className={HEAD}>{t('Another day of this week')}</h3>
      <ul>
        {days.map((day) => (
          <ChoiceRow
            key={day.id}
            title={day.title}
            note={day.state}
            start={day.start}
            onStart={onStart}
          />
        ))}
      </ul>
    </section>
  );
}

function RoutineList({ routines, onStart }: { routines: readonly Routine[]; onStart: () => void }) {
  const [text, setText] = useState('');
  const wanted = text.trim().toLowerCase();
  const found = routines.filter(({ name }) => name.toLowerCase().includes(wanted));
  return (
    <section>
      <h3 className={HEAD}>{t('A routine')}</h3>
      {routines.length > SEARCHED && (
        <input
          type="search"
          className="field mt-3"
          placeholder={t('Search routines')}
          aria-label={t('Search routines')}
          value={text}
          onChange={(event) => setText(event.target.value)}
        />
      )}
      {found.length === 0 && (
        <p className="py-2.5 text-[13.5px] text-mu">
          {routines.length === 0 ? t('You have no routines yet.') : t('No routine by that name.')}
        </p>
      )}
      <ul>
        {found.map((routine) => (
          <ChoiceRow
            key={routine.id}
            title={routineText(routine.name)}
            note={countOfExercises((routine.document.slots ?? []).length)}
            start={{ from: 'routine', routineId: routine.id }}
            onStart={onStart}
          />
        ))}
      </ul>
    </section>
  );
}

function Choices({ instead, onClose }: { instead: string | null; onClose: () => void }) {
  const { api } = useAuth();
  const today = todayString();
  const plan = useQuery({
    queryKey: ['plan-today', today],
    queryFn: () => api.get<TodayPlan>('/v1/plan/today', { day: today }),
  });
  const routines = useQuery({
    queryKey: ['routines'],
    queryFn: () => api.get<{ routines: Routine[] }>('/v1/routines'),
  });
  const program = plan.data?.program;
  const days = useRunDays(program && !isWaiting(program) ? program.program_id : null).data;
  return (
    <>
      <div className="mb-6 flex flex-wrap gap-2">
        <Link to={SMART_PATH} className="btn btn-secondary">
          {t('Smart workout')}
        </Link>
        <Link to={CARDIO_PATH} className="btn btn-secondary">
          {t('Cardio')}
        </Link>
        <StartButton
          request={{ from: 'empty' }}
          label={t('Empty workout')}
          className="btn btn-secondary"
          onStart={onClose}
        />
      </div>
      <DaysOfWeek days={days ? otherDaysOf(days, instead) : []} onStart={onClose} />
      {routines.data && <RoutineList routines={routines.data.routines} onStart={onClose} />}
      {instead && (
        <p className="mt-4 text-[13px] text-mu">
          {t('{training} stays planned unless you skip it.', { training: instead })}
        </p>
      )}
    </>
  );
}

const titleOf = (instead: string | null, isRest: boolean): string => {
  if (instead) return t('Instead of {training}', { training: instead });
  return isRest ? t('Train on your rest day') : t('Do something else');
};

/**
 * Something else to train than what Home leads with: another day of the program's week, a routine,
 * or one of the ways to train without a plan. `instead` is the planned training, by name.
 */
export function SomethingElse({
  instead = null,
  isRest = false,
}: {
  instead?: string | null;
  isRest?: boolean;
}) {
  const [isOpen, setOpen] = useState(false);
  const canTrain = useStart() !== null;
  if (!canTrain) return null;
  const close = () => setOpen(false);
  return (
    <>
      <button type="button" className="btn btn-secondary" onClick={() => setOpen(true)}>
        {isRest ? t('Train anyway') : t('Do something else')}
      </button>
      <Modal open={isOpen} title={titleOf(instead, isRest)} onClose={close}>
        <Choices instead={instead} onClose={close} />
      </Modal>
    </>
  );
}
