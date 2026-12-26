import { useLocation, useNavigate, useParams } from 'react-router-dom';
import type { Workout, WorkoutSummary } from '../../api/types';
import { EffortFor } from '../../prefs/EffortShown';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { useWellnessFocus } from '../../prefs/useWellnessFocus';
import { PageColumns } from '../../ui/PageColumns';
import { ErrorState, PageLoader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { WorkoutDetailDialogs } from './WorkoutDetailDialogs';
import { CardioSetModal } from './CardioSetModal';
import { WorkoutDetailsCard } from './WorkoutDetailParts';
import { WorkoutExerciseList, type ExerciseEdits } from './WorkoutExercises';
import { WorkoutHeader } from './WorkoutHeader';
import { WorkoutStats } from './WorkoutStats';
import { useSheetEdits } from './sheet/useSheetEdits';
import { ShareDialog } from './share/ShareDialog';
import { RoutineOffer } from './summary/RoutineOffer';
import { MuscleSets, NewBests } from './summary/SummarySections';
import { useRoutineOffer } from './summary/useRoutineOffer';
import { useWorkoutPage, useWorkoutSummary } from './useWorkoutDetail';
import { useWorkoutEffort } from './workoutPlan';
import { t } from '../../text/text';

type WorkoutPageState = ReturnType<typeof useWorkoutPage>;

interface BodyProps {
  workout: Workout;
  page: WorkoutPageState;
  summary: WorkoutSummary | undefined;
}

/** What the exercises can be changed by on the page of the lifter's own workout. */
const editsOf = (
  { actions, modals }: WorkoutPageState,
  sheet: ExerciseEdits['sheet'],
): ExerciseEdits => ({
  onAddSet: modals.addToExercise,
  onLogPlanned: modals.logPlanned,
  onEditSet: modals.editSet,
  onRemoveSet: (setId) => actions.removeSet.mutate(setId),
  onCardio: modals.setCardioTarget,
  sheet,
});

/** What it came to, the exercises and the details: beside each other on the desktop. */
function WorkoutBody({ workout, page, summary }: BodyProps) {
  const { form, actions, catalog, activityFor } = page;
  const sheet = useSheetEdits(workout);
  const desktop = useDesktop();
  const stats = <WorkoutStats {...{ workout, activityFor, summary }} />;
  const cameTo = summary && (
    <>
      <NewBests records={summary.records} />
      <MuscleSets muscles={summary.muscles} />
    </>
  );
  const details = (
    <WorkoutDetailsCard
      workout={workout}
      details={form}
      saving={actions.saveDetails.isPending}
      onSave={() => actions.saveDetails.mutate()}
    />
  );
  const exercises = (
    <WorkoutExerciseList
      workout={workout}
      nameOf={catalog.nameOf}
      activityFor={activityFor}
      edits={editsOf(page, sheet)}
      notes={summary?.notes ?? []}
      records={summary?.records ?? []}
    />
  );
  if (desktop)
    return (
      <PageColumns
        main={
          <>
            {stats}
            {exercises}
          </>
        }
        aside={
          <>
            {cameTo}
            {details}
          </>
        }
      />
    );
  return (
    <div className="space-y-4">
      {stats}
      {cameTo}
      {details}
      {exercises}
    </div>
  );
}

export function WorkoutDetailPage() {
  const { id = '' } = useParams();
  const page = useWorkoutPage(id);
  const { query } = page;
  if (query.isPending) return <PageLoader label={t('Loading workout…')} />;
  if (query.isError) return <ErrorState error={query.error} onRetry={() => void query.refetch()} />;
  return <OpenWorkout workout={query.data} page={page} />;
}

/** The image to share, and the details of a cardio set. */
function WorkoutPanels({
  workout,
  modals,
  summary,
}: Pick<BodyProps, 'workout' | 'summary'> & { modals: WorkoutPageState['modals'] }) {
  return (
    <>
      {modals.sharing && (
        <ShareDialog
          workout={workout}
          records={summary?.records ?? []}
          onClose={() => modals.setSharing(false)}
        />
      )}
      {modals.cardioTarget && (
        <CardioSetModal
          workoutId={workout.id}
          target={modals.cardioTarget}
          onClose={() => modals.setCardioTarget(null)}
        />
      )}
    </>
  );
}

function OpenWorkout({ workout, page }: { workout: Workout; page: WorkoutPageState }) {
  const navigate = useNavigate();
  const { actions, modals } = page;
  const summary = useWorkoutSummary(workout).data;
  const routine = useRoutineOffer(workout);
  const justFinished = (useLocation().state as { finished?: boolean } | null)?.finished === true;
  // In Wellness focus the lists of workouts and routines are hidden: it was opened from Today.
  const isWellness = useWellnessFocus();
  const back = isWellness ? '/' : '/progress?view=history';
  const offer = isWellness ? null : (summary?.routine_offer ?? null);
  const { effort, asked } = useWorkoutEffort(workout, modals.setTarget);
  const { prefs } = usePreferences();
  return (
    <EffortFor own={effort === null ? 'off' : 'on'}>
      <WorkoutHeader
        workout={workout}
        finishPending={actions.finish.isPending}
        pausePending={actions.pause.isPending}
        onPause={(step) => actions.pause.mutate(step)}
        onBack={() => navigate(back)}
        onReopen={() => actions.reopen.mutate()}
        onFinish={() => actions.finish.mutate()}
        onLogSet={() => modals.setPickerOpen(true)}
        onDelete={() => modals.setDeleteOpen(true)}
        onShare={() => modals.setSharing(true)}
        routineOffer={offer}
        onRoutine={() => offer && routine.take(offer)}
      />
      <RoutineOffer {...{ routine, offer, justFinished }} name={workout.name ?? ''} />
      <WorkoutBody workout={workout} page={page} summary={summary} />
      <WorkoutPanels {...{ workout, modals, summary }} />
      <WorkoutDetailDialogs
        workout={workout}
        pickerOpen={modals.pickerOpen}
        onClosePicker={() => modals.setPickerOpen(false)}
        onPickExercise={(exercise) => modals.pickExercise(workout, exercise)}
        setTarget={modals.setTarget}
        targetName={modals.targetName}
        units={{ unit: prefs.weightUnit, effort: asked }}
        onCloseSet={() => modals.setSetTarget(null)}
        deleteOpen={modals.deleteOpen}
        deleting={actions.removeWorkout.isPending}
        onCancelDelete={() => modals.setDeleteOpen(false)}
        onConfirmDelete={() =>
          actions.removeWorkout.mutate(undefined, {
            onSuccess: () => navigate(back),
          })
        }
      />
    </EffortFor>
  );
}
