import { ListPlus, Plus } from 'lucide-react';
import type { ReactNode } from 'react';
import type { PlanWeekVolume } from '../../api/types';
import { TextCell } from '../../ui/TextCell';
import { reachChoices, reachLabel, type Reach } from '../reach';
import { useDesk } from './useDesk';
import { countOfExercises, countOfSets } from '../../text/counts';
import { t } from '../../text/text';

/** "6 exercises · 10 working sets · about 50 min": the counts of the server, for the open day. */
export function dayFacts(week: PlanWeekVolume | undefined, dayId: string): string {
  const day = week?.days.find((entry) => entry.day_id === dayId);
  if (!day || day.exercises === 0) return '';
  return [
    countOfExercises(day.exercises),
    ...(day.work_sets > 0 ? [countOfSets(day.work_sets)] : []),
    t('about {minutes} min', { minutes: day.minutes }),
  ].join(' · ');
}

function ReachSelect() {
  const { week, weekCount, unit, reach, setReach } = useDesk();
  const choices = reachChoices(week, weekCount);
  if (choices.length === 0) return null;
  return (
    <label className="flex items-center gap-1.5 text-[13px] text-mu">
      {t('Changes go to')}
      <select
        className="cell-field cell-select w-auto text-tx"
        value={reach}
        onChange={(event) => setReach(event.target.value as Reach)}
      >
        {choices.map((choice) => (
          <option key={choice} value={choice}>
            {reachLabel(choice, week, unit)}
          </option>
        ))}
      </select>
    </label>
  );
}

/** The open day: its name, what it takes, how far changes reach, and its exercises. */
export function DayPane({
  volume,
  summary,
  onEmptyRow,
  onLibrary,
  children,
}: {
  volume: PlanWeekVolume | undefined;
  /** The way to the week's sets. */
  summary: ReactNode;
  onEmptyRow: () => void;
  onLibrary: () => void;
  children: ReactNode;
}) {
  const desk = useDesk();
  const { day, kind, program } = desk;
  if (program.days.length === 0)
    return (
      <p className="px-5 py-6 text-[13.5px] text-mu">{t('No days yet. Add the first one.')}</p>
    );
  const facts = dayFacts(volume, day.id);
  return (
    <div className="px-5 pb-10 pt-4">
      <div className="flex flex-wrap items-center gap-x-3 gap-y-2 pb-3">
        <div className="min-w-48 flex-1">
          <TextCell
            value={day.name}
            label={kind === 'program' ? t('Name of the day') : t('Name of the routine')}
            isValid={(text) => text.trim() !== ''}
            onCommit={(name) =>
              desk.editDay(
                (entry) => ({ ...entry, name: name.trim() }),
                kind === 'program'
                  ? t('rename {name}', { name: day.name })
                  : t('rename the routine'),
              )
            }
            className="-ml-1.5 text-[15px] font-semibold"
          />
          <p className="flex min-h-[18px] flex-wrap gap-x-2 text-xs text-mu">
            {facts && <span>{facts}</span>}
            {summary}
          </p>
        </div>
        <ReachSelect />
        <div className="flex gap-2">
          <button type="button" className="btn btn-ghost" onClick={onEmptyRow}>
            <Plus size={14} /> {t('Empty row')}
          </button>
          <button type="button" className="btn btn-secondary" onClick={onLibrary}>
            <ListPlus size={15} /> {t('From library')}
          </button>
        </div>
      </div>
      {children}
    </div>
  );
}
