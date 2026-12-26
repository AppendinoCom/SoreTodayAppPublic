import { Pencil, Plus, Trash2 } from 'lucide-react';
import type { ReactNode } from 'react';
import { Link } from 'react-router-dom';
import type { LoggedSet, Workout, WorkoutExercise, WorkoutSummary } from '../../api/types';
import type { ActivityFor } from '../../cardio/activityOf';
import { percentWords } from '../../editor/percent';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { formatWeightOf, type AppPrefsWeb, type WeightUnit } from '../../prefs/appPrefs';
import { effortText } from '../../prefs/effort';
import { useEffortShown } from '../../prefs/EffortShown';
import { RecordMark } from '../../stats/RecordMark';
import { recordSetsOf } from '../../stats/recordSets';
import { cn } from '../../ui/cn';
import { EmptyState, SectionCard } from '../../ui/States';
import { Status } from '../../ui/Status';
import { CardioExerciseCard, type SetEdits } from './CardioExerciseCard';
import { phasesOf } from './cardioRow';
import type { CardioTarget } from './cardioSet';
import { SheetMenu } from './sheet/SheetMenu';
import type { SheetEdits } from './sheet/useSheetEdits';
import { DayNote } from './summary/DayNote';
import { PlannedExerciseCard } from './PlannedExerciseCard';
import { plannedExercises, type PlannedExercise } from './plannedExercises';
import { t } from '../../text/text';

/** "28 kg × 10", as the app writes a set; time and distance where those were logged. */
function setSummary(set: LoggedSet, unit: WeightUnit): string {
  const weight =
    set.weight_text ?? (set.weight !== null ? formatWeightOf(set.weight, unit, 2) : null);
  const main = [weight, set.reps !== null ? String(set.reps) : null].filter(Boolean).join(' × ');
  const parts = [main];
  if (set.seconds !== null) parts.push(t('{seconds} s', { seconds: set.seconds }));
  if (set.meters !== null) parts.push(`${set.meters} m`);
  return parts.filter(Boolean).join(' · ') || t('Nothing logged');
}

const SET_KIND: Record<string, string> = {
  drop: t('Drop'),
  partial: t('Partials'),
  hold: t('Hold'),
  myoRep: t('Myo-rep'),
  extension: t('Extension'),
  failure: t('Failure'),
};

/** How the lifter reads weights and effort. */
type Units = Pick<AppPrefsWeb, 'weightUnit' | 'effortScale'>;

const SetButtons = ({ set, edit }: { set: LoggedSet; edit: SetEdits }) => (
  <div className="flex items-center gap-0.5">
    <button
      type="button"
      className="btn btn-ghost btn-icon"
      aria-label={t('Edit set')}
      onClick={() => edit.onEditSet(set)}
    >
      <Pencil size={15} />
    </button>
    <button
      type="button"
      className="btn btn-ghost btn-icon text-mu hover:text-rd"
      aria-label={t('Delete set')}
      onClick={() => edit.onRemoveSet(set.id)}
    >
      <Trash2 size={15} />
    </button>
  </div>
);

/** One set as in the app's workout detail: number (W for a warm-up), weight × reps, effort. */
function WorkoutSetRow({
  set,
  units,
  isRecord,
  edit,
}: {
  set: LoggedSet;
  units: Units;
  isRecord: boolean;
  edit: SetEdits | null;
}) {
  const warmup = set.type === 'warmup';
  const kind = SET_KIND[set.type];
  return (
    <li className="flex items-center gap-3 py-2 lg:py-1">
      <span
        className={cn(
          'grid h-8 w-8 shrink-0 place-items-center rounded-full font-mono text-[13px]',
          'lg:h-auto lg:w-5 lg:place-items-start',
          warmup ? 'bg-aml text-am' : 'bg-seg text-tx',
          'lg:bg-transparent lg:text-mu',
        )}
        aria-label={warmup ? t('Warm-up') : t('Set {number}', { number: set.set_index + 1 })}
      >
        {warmup ? t('W') : set.set_index + 1}
      </span>
      <p
        className={cn(
          'min-w-0 flex-1 text-body-lg tabular-nums lg:text-[13.5px]',
          warmup && 'text-mu',
        )}
      >
        {setSummary(set, units.weightUnit)}
        {kind && <span className="ml-2 text-secondary text-mu">{kind}</span>}
        {isRecord && (
          <span className="ml-2 text-[13px]">
            <RecordMark />
          </span>
        )}
      </p>
      {set.rir !== null && (
        <span className="text-secondary text-mu">{effortText(set.rir, units.effortScale)}</span>
      )}
      {edit && <SetButtons set={set} edit={edit} />}
    </li>
  );
}

/** What the exercises of a workout can be changed by. */
export interface ExerciseEdits {
  onAddSet: (row: WorkoutExercise) => void;
  onLogPlanned: (planned: PlannedExercise) => void;
  onEditSet: (set: LoggedSet, exerciseName: string) => void;
  onRemoveSet: (setId: string) => void;
  onCardio: (target: CardioTarget) => void;
  /** What else can be done with an exercise; null while the workout is going on. */
  sheet: SheetEdits | null;
}

interface ListProps {
  workout: Workout;
  nameOf: (id: string) => string;
  activityFor: ActivityFor;
  /** Null where the workout is only read, such as a client's. */
  edits: ExerciseEdits | null;
  /** The note written on each exercise that day. */
  notes: WorkoutSummary['notes'];
  /** The bests the workout beat. */
  records: WorkoutSummary['records'];
}

/** The sets of an exercise that are records, in whichever place of the workout it was done. */
function recordsIn({ workout, records }: ListProps, exerciseId: string): ReadonlySet<LoggedSet> {
  const isOf = ({ exercise_id: id }: { exercise_id: string }) => id === exerciseId;
  return recordSetsOf(
    workout.exercises.filter(isOf).flatMap(({ sets }) => sets),
    records.filter(isOf).map(({ kind }) => kind),
  );
}

/** The other actions of an exercise of the workout, by its row or its slot. */
function menuOf(
  { edits, nameOf }: ListProps,
  place: { exercise_id: string; slot_id: string | null },
): ReactNode {
  const exercise = edits?.sheet?.of(place);
  if (!edits?.sheet || !exercise) return null;
  return <SheetMenu {...{ exercise, sheet: edits.sheet, name: nameOf(place.exercise_id) }} />;
}

/** What was logged of one exercise: the parts of a session of cardio, or the sets of a lift. */
function LoggedExercise({ row, ...list }: ListProps & { row: WorkoutExercise }) {
  const { workout, activityFor, edits } = list;
  const { prefs } = usePreferences();
  const activity = activityFor(row);
  const exerciseName = list.nameOf(row.exercise_id);
  const editsWith = (onEditSet: (set: LoggedSet) => void): SetEdits | null =>
    edits && {
      ...{ onEditSet, onRemoveSet: edits.onRemoveSet },
      onAddSet: () => edits.onAddSet(row),
    };
  const note = list.notes.find((each) => each.exercise_id === row.exercise_id)?.note.text;
  const shared = { row, exerciseName, note, menu: menuOf(list, row) };
  if (!activity)
    return (
      <WorkoutExerciseCard
        {...shared}
        units={prefs}
        records={recordsIn(list, row.exercise_id)}
        edit={editsWith((set) => edits?.onEditSet(set, exerciseName))}
      />
    );
  return (
    <CardioExerciseCard
      {...shared}
      activity={activity}
      phases={phasesOf(workout, row)}
      onDetails={() =>
        edits?.onCardio({ mode: 'session', workoutExerciseId: row.id, activity, exerciseName })
      }
      edit={editsWith((set) => edits?.onCardio({ mode: 'edit', set, activity, exerciseName }))}
    />
  );
}

export function WorkoutExerciseList(list: ListProps) {
  const { workout, nameOf, edits } = list;
  const sheet = edits?.sheet ?? null;
  const isShown = (place: { exercise_id: string; slot_id: string | null }) =>
    !sheet?.isRemoved(sheet.of(place)?.key ?? '');
  const rows = workout.exercises.filter(isShown);
  const planned = plannedExercises(workout, {
    ...{ effort: useEffortShown(), percent: percentWords({ nameOf }) },
    sheet: sheet?.exercises,
  }).filter(({ exerciseId, slotId }) => isShown({ exercise_id: exerciseId, slot_id: slotId }));
  if (rows.length === 0 && planned.length === 0) {
    return (
      <EmptyState
        title={t('No sets logged')}
        body={edits ? t('Use Log set to add the first set and exercise.') : undefined}
      />
    );
  }
  return (
    <>
      {rows.map((row) => (
        <LoggedExercise key={row.id} row={row} {...list} />
      ))}
      {planned.map((entry) => (
        <PlannedExerciseCard
          key={entry.slotId}
          planned={entry}
          exerciseName={nameOf(entry.exerciseId)}
          note={list.notes.find((each) => each.exercise_id === entry.exerciseId)?.note.text}
          menu={menuOf(list, { exercise_id: entry.exerciseId, slot_id: entry.slotId })}
          onLogSet={edits && (() => edits.onLogPlanned(entry))}
        />
      ))}
    </>
  );
}

function WorkoutExerciseCard({
  row,
  units,
  records,
  exerciseName,
  edit,
  note,
  menu,
}: {
  row: WorkoutExercise;
  note: string | undefined;
  menu: ReactNode;
  units: Units;
  records: ReadonlySet<LoggedSet>;
  exerciseName: string;
  edit: SetEdits | null;
}) {
  return (
    <SectionCard
      title={exerciseName}
      actions={
        edit && (
          <>
            <Link
              to={`/progress/exercises/${encodeURIComponent(row.exercise_id)}`}
              className="link text-sm"
            >
              {t('Records')}
            </Link>
            <button type="button" className="btn btn-secondary btn-sm" onClick={edit.onAddSet}>
              <Plus size={14} /> {t('Add set')}
            </button>
            {menu}
          </>
        )
      }
    >
      {(row.skipped || row.completed_at) && (
        <div className="mb-2 flex flex-wrap gap-3">
          {row.skipped && <Status>{t('Skipped')}</Status>}
          {row.completed_at && <Status tone="warn">{t('Completed early')}</Status>}
        </div>
      )}
      {row.sets.length === 0 ? (
        <p className="text-sm text-mu">{t('No sets logged for this exercise.')}</p>
      ) : (
        <ul className="divide-y divide-divider lg:-mt-2 lg:divide-line">
          {row.sets.map((set) => (
            <WorkoutSetRow key={set.id} {...{ set, units, edit }} isRecord={records.has(set)} />
          ))}
        </ul>
      )}
      <DayNote text={note} />
    </SectionCard>
  );
}
