import { Pencil, Plus, Trash2 } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { LoggedSet, WorkoutExercise } from '../../api/types';
import { detailsText, doneText } from '../../cardio/details';
import { PART_COLOR } from '../../cardio/labels';
import type { CardioActivity, PartKind } from '../../cardio/types';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { cn } from '../../ui/cn';
import { SectionCard } from '../../ui/States';
import { Status } from '../../ui/Status';
import { DayNote } from './summary/DayNote';
import { extraSets, type CardioPhase } from './cardioRow';
import { Splits } from './Splits';
import { inSentence, t } from '../../text/text';

/** What the sets of an exercise can be changed by. */
export interface SetEdits {
  onAddSet: () => void;
  onEditSet: (set: LoggedSet) => void;
  onRemoveSet: (setId: string) => void;
}

/** Kept to the end of a line that wraps. */
const DOT = '\u00a0· ';

/** One part of a session: what it was, how long and far, and what the machine showed. */
function PartRow({
  name,
  kind,
  set,
  activity,
  edit,
}: {
  name: string;
  kind?: PartKind;
  set: LoggedSet | null;
  activity: CardioActivity;
  edit: SetEdits | null;
}) {
  const { distanceUnit } = usePreferences().prefs;
  const done = set && doneText(set, activity.pace_style, distanceUnit).join(DOT);
  const details = set ? detailsText(set.cardio, activity).join(DOT) : '';
  return (
    <li className="flex items-center gap-3 py-2 lg:min-h-8 lg:py-1">
      <div className="min-w-0 flex-1 lg:flex lg:items-center lg:gap-3">
        <span className="flex w-24 shrink-0 items-center gap-2 text-[13px] text-mu">
          {kind && <span className={cn('h-2 w-2 shrink-0 rounded-full', PART_COLOR[kind])} />}
          {name}
        </span>
        <p className="min-w-0 flex-1 text-body-lg tabular-nums lg:text-[13.5px]">
          {set ? done || t('Nothing logged') : <span className="text-li">{t('Not run')}</span>}
          {details && <span className="block text-secondary text-mu">{details}</span>}
        </p>
      </div>
      {set && edit && (
        <div className="flex items-center gap-0.5">
          <button
            type="button"
            className="btn btn-ghost btn-icon"
            aria-label={t('Edit {name}', { name: inSentence(name) })}
            onClick={() => edit.onEditSet(set)}
          >
            <Pencil size={15} />
          </button>
          <button
            type="button"
            className="btn btn-ghost btn-icon text-mu hover:text-rd"
            aria-label={t('Delete {name}', { name: inSentence(name) })}
            onClick={() => edit.onRemoveSet(set.id)}
          >
            <Trash2 size={15} />
          </button>
        </div>
      )}
    </li>
  );
}

function CardActions({
  row,
  edit,
  menu,
  onDetails,
}: {
  row: WorkoutExercise;
  edit: SetEdits;
  menu: ReactNode;
  onDetails: () => void;
}) {
  return (
    <>
      <Link
        to={`/progress/exercises/${encodeURIComponent(row.exercise_id)}`}
        className="link text-sm"
      >
        {t('Records')}
      </Link>
      {row.sets.length > 1 && (
        <button type="button" className="btn btn-secondary btn-sm" onClick={onDetails}>
          {t('Session details')}
        </button>
      )}
      <button type="button" className="btn btn-secondary btn-sm" onClick={edit.onAddSet}>
        <Plus size={14} /> {t('Add segment')}
      </button>
      {menu}
    </>
  );
}

/** A cardio exercise of a finished workout: its parts as planned with what was done of each. */
export function CardioExerciseCard({
  row,
  activity,
  phases,
  exerciseName,
  edit,
  onDetails,
  note,
  menu,
}: {
  row: WorkoutExercise;
  note: string | undefined;
  menu: ReactNode;
  activity: CardioActivity;
  /** Null when it was not planned as a session with parts. */
  phases: CardioPhase[] | null;
  exerciseName: string;
  /** Null where the workout is only read. */
  edit: SetEdits | null;
  onDetails: () => void;
}) {
  const rest = phases ? extraSets(row, phases) : row.sets;
  const shared = { activity, edit };
  const restName = (index: number): string => {
    if (phases) return t('Extra');
    return row.sets.length > 1 ? t('Segment {number}', { number: index + 1 }) : t('Session');
  };
  return (
    <SectionCard
      title={exerciseName}
      actions={edit && <CardActions {...{ row, edit, menu, onDetails }} />}
    >
      {row.skipped && <Status>{t('Skipped')}</Status>}
      <ul className="divide-y divide-divider lg:-mt-2 lg:divide-line">
        {phases?.map((phase, index) => (
          <PartRow key={index} name={phase.name} kind={phase.kind} set={phase.logged} {...shared} />
        ))}
        {rest.map((set, index) => (
          <PartRow key={set.id} name={restName(index)} set={set} {...shared} />
        ))}
      </ul>
      {row.sets.length === 0 && !phases && (
        <p className="text-sm text-mu">{t('No segments logged for this exercise.')}</p>
      )}
      <Splits row={row} />
      <DayNote text={note} />
    </SectionCard>
  );
}
