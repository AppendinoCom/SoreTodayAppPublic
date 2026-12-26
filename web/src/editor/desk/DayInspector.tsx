import { X } from 'lucide-react';
import type { ReactNode } from 'react';
import type { PlanWeekVolume } from '../../api/types';
import { weekName } from '../program';
import { weekOf } from '../programResolve';
import { WholeRule } from '../RuleField';
import { dayActions } from './deskActions';
import { useDesk } from './useDesk';
import { WeekSummary } from './WeekSummary';
import { t } from '../../text/text';

/** The rule and the note of the open day, for all of its exercises. */
function DayFields() {
  const desk = useDesk();
  const { day, dayId, program, kind, weekCount, unit } = desk;
  const { setNote, setProgression } = dayActions(desk);
  if (!program.days.some((entry) => entry.id === dayId)) return null;
  const isRoutine = kind === 'routine';
  return (
    <section>
      <h3 className="desk-label">{t('Progression')}</h3>
      <WholeRule
        what={isRoutine ? 'routine' : 'day'}
        rule={day.progression}
        onPick={setProgression}
        className="cell-field cell-field-boxed"
      />
      <h3 className="desk-label">{t('Note')}</h3>
      <textarea
        className="cell-field cell-field-boxed"
        rows={3}
        aria-label={isRoutine ? t('Note of the routine') : t('Note of the day')}
        placeholder={
          isRoutine ? t('Shown at the top of the routine') : t('Shown at the top of the day')
        }
        value={day.note ?? ''}
        onChange={(event) => setNote(event.target.value)}
      />
      {weekCount > 1 && (
        <p className="mt-1 text-[12px] text-li">
          {t('Same in every {unit, select, Cycle{cycle} other{week}}', { unit })}
        </p>
      )}
    </section>
  );
}

/** What the detail pane shows while no exercise is picked: the week's sets and the day itself. */
export function DayInspector({
  volume,
  isError,
  children,
}: {
  volume: PlanWeekVolume | undefined;
  isError: boolean;
  children?: ReactNode;
}) {
  const { day, program, week, weekCount, unit, setDetailOpen } = useDesk();
  const title =
    weekCount > 0
      ? t('Sets per muscle, {week}', { week: weekName(weekOf(program, week), week, unit) })
      : program.days.length > 1
        ? t('Sets per muscle, all days')
        : t('Sets per muscle');
  return (
    <>
      <div className="flex items-start gap-2">
        <h2 className="min-w-0 flex-1 text-[15px] font-semibold leading-snug">{day.name}</h2>
        <button
          type="button"
          className="btn btn-ghost btn-icon wide:hidden"
          aria-label={t('Close the details')}
          onClick={() => setDetailOpen(false)}
        >
          <X size={16} />
        </button>
      </div>
      <WeekSummary week={volume} title={title} isError={isError} unit={unit} />
      {children}
      <DayFields />
    </>
  );
}
