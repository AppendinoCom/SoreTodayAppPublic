import { useQueries } from '@tanstack/react-query';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import type { ExerciseHistory } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import type { WeightUnit } from '../../prefs/appPrefs';
import { Status } from '../../ui/Status';
import { ReadinessOffer } from '../../wellness/ReadinessOffer';
import { bestOf, lastTimeOf, type PreviewSlot, type ProgramToday, type UpNext } from './homeView';
import { AlsoTodayList } from './AlsoTodayList';
import { DoneAlready, MissedYesterday } from './DoneToday';
import { LeadActions } from './LeadActions';
import { RestDay } from './RestDay';
import type { TodaySoFar } from './useHomeData';
import { t } from '../../text/text';

/** Enough to know the day by; the rest opens on demand. */
const SHOWN = 5;

/** What each shown exercise did last and its best, from the exercise history of the API. */
function useSlotHistories(slots: readonly PreviewSlot[]) {
  const { api } = useAuth();
  const ids = [...new Set(slots.flatMap((slot) => (slot.exerciseId ? [slot.exerciseId] : [])))];
  const results = useQueries({
    queries: ids.map((id) => ({
      queryKey: ['exercise-history', id, 'last'],
      queryFn: () =>
        api.get<ExerciseHistory>(`/v1/exercises/${encodeURIComponent(id)}/history?limit=1`),
      staleTime: 60_000,
      retry: false,
    })),
  });
  return new Map(ids.map((id, index) => [id, results[index]!]));
}

const NUMBER_CELL = 'whitespace-nowrap border-b border-line py-2.5 pl-4 text-right tabular-nums';

function PreviewRow({
  slot,
  history,
  loading,
  unit,
}: {
  slot: PreviewSlot;
  history: ExerciseHistory | undefined;
  loading: boolean;
  unit: WeightUnit;
}) {
  const shown = (value: string | null) => (loading ? '' : (value ?? '–'));
  return (
    <tr>
      <td className="w-[40%] max-w-0 truncate border-b border-line py-2.5">
        {slot.exerciseId ? (
          <Link
            to={`/progress/exercises/${encodeURIComponent(slot.exerciseId)}`}
            className="hover:underline"
            title={slot.name}
          >
            {slot.name}
          </Link>
        ) : (
          slot.name
        )}
      </td>
      <td className={NUMBER_CELL}>
        {slot.asPlanned && (
          <s className="mr-3 text-mu" title={t('As planned')}>
            {slot.asPlanned}
          </s>
        )}
        {slot.plan}
      </td>
      <td className={`${NUMBER_CELL} text-mu`}>
        {shown(history ? lastTimeOf(history, unit) : null)}
      </td>
      <td className={NUMBER_CELL}>{shown(history ? bestOf(history, unit) : null)}</td>
    </tr>
  );
}

function PreviewTable({ slots, unit }: { slots: readonly PreviewSlot[]; unit: WeightUnit }) {
  const [all, setAll] = useState(false);
  const shown = all ? slots : slots.slice(0, SHOWN);
  const histories = useSlotHistories(shown);
  const more = slots.length - shown.length;
  return (
    <div className="mt-4 overflow-x-auto">
      <table
        className="w-full border-collapse text-[13.5px]"
        aria-label={t('Exercises of the day')}
      >
        <thead>
          <tr className="text-th text-mu">
            <th className="border-b border-line py-1.5 text-left font-normal">{t('Exercise')}</th>
            {[t('Plan'), t('Last time'), t('Best')].map((head) => (
              <th
                key={head}
                className="whitespace-nowrap border-b border-line py-1.5 pl-4 text-right font-normal"
              >
                {head}
              </th>
            ))}
          </tr>
        </thead>
        <tbody>
          {shown.map((slot) => {
            const history = slot.exerciseId ? histories.get(slot.exerciseId) : undefined;
            return (
              <PreviewRow
                key={slot.id}
                slot={slot}
                history={history?.data}
                loading={history?.isPending ?? false}
                unit={unit}
              />
            );
          })}
        </tbody>
      </table>
      {more > 0 && (
        <button
          type="button"
          className="w-full border-b border-line py-2.5 text-left text-[13.5px] text-mu hover:text-tx"
          onClick={() => setAll(true)}
        >
          {t('{more, plural, one{{more} more exercise} other{{more} more exercises}}', { more })}
        </button>
      )}
    </div>
  );
}

/** Home's first section: the day up next, its exercises with the last time and the best. */
export function UpNextSection({
  next,
  program,
  unit,
  today,
}: {
  next: UpNext;
  program: ProgramToday | null;
  unit: WeightUnit;
  today: TodaySoFar;
}) {
  return (
    <section aria-label={next.eyebrow}>
      <p className="flex flex-wrap items-center gap-x-3 text-xs text-mu">
        {next.eyebrow}
        <MissedYesterday missed={today.missed} />
      </p>
      <h2 className="mt-1 text-[28px] font-semibold leading-[1.15] tracking-[-0.025em]">
        {next.title}
      </h2>
      {(next.meta.length > 0 || next.weekNote) && (
        <p className="mt-1 flex flex-wrap items-center gap-x-3 text-mu">
          <span>{next.meta.join(' · ')}</span>
          {next.weekNote && <Status tone="warn">{next.weekNote}</Status>}
        </p>
      )}
      <ReadinessOffer session={next.title} className="mt-4" />
      {next.slots.length > 0 && <PreviewTable slots={next.slots} unit={unit} />}
      {next.rest && <RestDay {...next.rest} />}
      <LeadActions next={next} program={program} />
      <AlsoTodayList items={next.also} />
      <DoneAlready done={today.done} />
    </section>
  );
}
