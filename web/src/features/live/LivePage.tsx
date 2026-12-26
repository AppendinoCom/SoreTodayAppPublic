import { Gauge, Pause, Plus } from 'lucide-react';
import { useEffect, useState } from 'react';
import { Link, Navigate, useParams } from 'react-router-dom';
import type { LiveWorkout } from '../../api/types';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { prepareShell } from '../../live/kept/keptShell';
import { isGone, type LiveStore } from '../../live/liveStores';
import { useScreenOn } from '../../live/rest/useRest';
import { shownValues, tickedValues } from '../../live/sets/setEntry';
import { readinessText } from '../../live/sets/tipText';
import { isAllDone } from '../../live/progress';
import { rowKey } from '../../live/types';
import { useLiveWorkout } from '../../live/useLiveWorkout';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { NoticeLine } from '../../ui/NoticeLine';
import { Drawer } from '../../ui/Overlay';
import { PageColumns } from '../../ui/PageColumns';
import { EmptyState, ErrorState, PageLoader } from '../../ui/States';
import { useDesktop } from '../../ui/useDesktop';
import { Outline } from './aside/Outline';
import { PastSessions } from './aside/PastSessions';
import { ExerciseBlock } from './ExerciseBlock';
import { FinishDialog } from './FinishDialog';
import { LiveHeader, WaitingLine } from './LiveHeader';
import { LivePageContext, type LivePageValue } from './livePageContext';
import { OrderDialog } from './OrderDialog';
import { MovementDrawer } from './MovementDrawer';
import { NotesDrawer } from './notes/NotesDrawer';
import { WorkoutNotes } from './notes/WorkoutNotes';
import { PlanDrawers } from './plan/PlanDrawers';
import { PlatesDialog } from './PlatesDialog';
import { RestBar } from './RestBar';
import { focusSet } from './rows/setFocus';
import { useLivePageState, type OpenPanel } from './useLivePageState';
import { useWorkoutSteps } from './useWorkoutSteps';
import { t } from '../../text/text';

type Dialog = 'finish' | 'reset' | 'discard' | 'order' | 'add' | null;

function PlatesPanel({
  page: { training, units, typed },
  panel: { exercise, line },
  onClose,
}: {
  page: LivePageValue;
  panel: Extract<OpenPanel, { kind: 'plates' }>;
  onClose: () => void;
}) {
  if (exercise.bar === null) return null;
  const values =
    line.logged ?? tickedValues(exercise, line, typed[rowKey(exercise.key, line)], units);
  return (
    <PlatesDialog
      exercise={exercise}
      bar={exercise.bar}
      weight={values?.weight ?? null}
      onUse={(weight) => {
        const shown = shownValues(
          { weight, weight_text: null, reps: null, seconds: null, meters: null, rir: null },
          ...([line, exercise, units] as const),
        );
        training.type(exercise, line, { load: shown.load });
        if (line.logged !== null) training.commit(exercise, line);
      }}
      onClose={onClose}
    />
  );
}

function Panels({
  page,
  panel,
  onClose,
}: {
  page: LivePageValue;
  panel: OpenPanel;
  onClose: () => void;
}) {
  if (panel?.kind === 'history')
    return (
      <Drawer open title={panel.exercise.name ?? t('History')} onClose={onClose}>
        <PastSessions exercise={panel.exercise} workoutId={page.workout.id} named={false} />
      </Drawer>
    );
  if (panel?.kind === 'notes') return <NotesDrawer exercise={panel.exercise} onClose={onClose} />;
  if (panel?.kind === 'movement')
    return <MovementDrawer exercise={panel.exercise} onClose={onClose} />;
  if (panel?.kind === 'swap' || panel?.kind === 'sets')
    return <PlanDrawers kind={panel.kind} exercise={panel.exercise} onClose={onClose} />;
  if (panel?.kind === 'plates') return <PlatesPanel page={page} panel={panel} onClose={onClose} />;
  return null;
}

interface DialogsProps {
  page: LivePageValue;
  dialog: Dialog;
  steps: ReturnType<typeof useWorkoutSteps>;
  onClose: () => void;
}

/** What is asked before the whole workout is emptied or thrown away. */
function EndDialogs({ page: { training }, dialog, steps, onClose }: DialogsProps) {
  return (
    <>
      <ConfirmDialog
        open={dialog === 'reset'}
        title={t('Start this workout over?')}
        body={t('Everything logged, skipped or swapped in it will be removed.')}
        confirmLabel={t('Reset workout')}
        danger
        onConfirm={() => {
          training.startOver();
          onClose();
        }}
        onCancel={onClose}
      />
      <ConfirmDialog
        open={dialog === 'discard'}
        title={t('Discard workout?')}
        body={t('The workout and every set logged in it are deleted, on the phone too.')}
        confirmLabel={t('Discard workout')}
        danger
        busy={steps.busy}
        onConfirm={steps.discard}
        onCancel={onClose}
      />
    </>
  );
}

/** The dialogs of the workout as a whole. */
function Dialogs({ page, dialog, steps, onClose }: DialogsProps) {
  const { workout, training, cardio } = page;
  const isDesktop = useDesktop();
  const entered = workout.exercises.flatMap((exercise) => training.enteredIn(exercise)).length;
  if (dialog === 'finish')
    return (
      <FinishDialog
        {...{ workout, entered, busy: steps.busy, onClose, onDiscard: steps.discard }}
        runs={cardio.isRunning()}
        onFinish={(tickEntered) => {
          cardio.endAll(Date.now());
          if (tickEntered) workout.exercises.forEach(training.tickEntered);
          steps.finish();
        }}
      />
    );
  if (dialog === 'order')
    return <OrderDialog exercises={workout.exercises} onOrder={training.order} onClose={onClose} />;
  return (
    <>
      <EndDialogs {...{ page, dialog, steps, onClose }} />
      <ExercisePicker
        open={dialog === 'add'}
        title={t('Add an exercise')}
        onClose={onClose}
        onPick={(picked) => {
          const key = training.addExercise(picked);
          onClose();
          page.choose(key);
          requestAnimationFrame(() => {
            page.show(key);
            if (isDesktop) focusSet(rowKey(key, { type: 'working', set_index: 0 }));
          });
        }}
      />
    </>
  );
}

function Aside({ page }: { page: LivePageValue }) {
  const { workout, chosen } = page;
  const exercise = workout.exercises.find((each) => each.key === chosen);
  return (
    <div className="hidden space-y-8 wide:sticky wide:top-[77px] wide:block">
      {workout.exercises.length > 0 && <Outline />}
      {exercise && <PastSessions exercise={exercise} workoutId={workout.id} />}
    </div>
  );
}

function Exercises({ page, onAdd }: { page: LivePageValue; onAdd: () => void }) {
  const { workout } = page;
  if (workout.exercises.length === 0)
    return (
      <EmptyState
        title={t('No exercises yet')}
        action={
          <button type="button" className="btn btn-secondary" onClick={onAdd}>
            <Plus size={16} aria-hidden /> {t('Add exercise')}
          </button>
        }
      />
    );
  return (
    <div>
      {workout.exercises.map((exercise) => (
        <ExerciseBlock key={exercise.key} exercise={exercise} />
      ))}
      <div className="border-t border-line pt-3">
        <button type="button" className="btn btn-secondary max-lg:w-full" onClick={onAdd}>
          <Plus size={16} aria-hidden /> {t('Add exercise')}
        </button>
      </div>
    </div>
  );
}

interface RunningProps {
  workout: LiveWorkout;
  store: LiveStore;
  /** The server is out of reach; `onRetry` asks it again. */
  waiting: boolean;
  onRetry: () => void;
}

/** How the workout was eased for the day's Readiness, with the way back to the plan. */
function ReadinessNotice({
  readiness,
  onUndo,
}: {
  readiness: NonNullable<LiveWorkout['readiness']>;
  onUndo: () => void;
}) {
  return (
    <NoticeLine
      icon={Gauge}
      tone="warn"
      ruled
      className="mb-2"
      data-testid="readiness-notice"
      actions={
        <button type="button" className="link" onClick={onUndo}>
          {readiness.cardio_only ? t('Keep original') : t('Undo')}
        </button>
      }
    >
      {readinessText(readiness)}
    </NoticeLine>
  );
}

function Running({ workout, store, waiting, onRetry }: RunningProps) {
  const { page, panel, closePanel } = useLivePageState(workout, store);
  const steps = useWorkoutSteps(workout);
  const [dialog, setDialog] = useState<Dialog>(null);
  useScreenOn(workout.paused_at === null);
  const entered = () => workout.exercises.some((each) => page.training.enteredIn(each).length > 0);
  return (
    <LivePageContext.Provider value={page}>
      <LiveHeader
        {...{ workout, outbox: store.outbox, busy: steps.busy, onPause: steps.pause }}
        onReorder={() => setDialog('order')}
        onReset={() => setDialog('reset')}
        onDiscard={() => setDialog('discard')}
        onFinish={() => (isAllDone(workout) && !entered() ? steps.finish() : setDialog('finish'))}
      />
      <WaitingLine {...{ outbox: store.outbox, waiting, onRetry }} />
      {workout.paused_at !== null && (
        <NoticeLine
          icon={Pause}
          tone="mu"
          ruled
          className="mb-2"
          actions={
            <button type="button" className="link" disabled={steps.busy} onClick={steps.pause}>
              {t('Resume')}
            </button>
          }
        >
          {t('Workout paused')}
        </NoticeLine>
      )}
      {workout.readiness && (
        <ReadinessNotice readiness={workout.readiness} onUndo={page.training.undoReadiness} />
      )}
      {/* Grows, so the rest stands at the foot of the window in a short workout too. */}
      <div className="flex-1 pb-4 lg:pb-6">
        <PageColumns
          main={
            <div>
              <WorkoutNotes />
              <Exercises page={page} onAdd={() => setDialog('add')} />
            </div>
          }
          aside={<Aside page={page} />}
        />
      </div>
      <RestBar workout={workout} chosen={page.chosen} units={page.units} />
      <Panels page={page} panel={panel} onClose={closePanel} />
      <Dialogs page={page} dialog={dialog} steps={steps} onClose={() => setDialog(null)} />
    </LivePageContext.Provider>
  );
}

const Gone = () => (
  <EmptyState
    title={t('This workout is gone')}
    body={t('It was deleted, here or on another device.')}
    action={
      <Link to="/" className="btn btn-secondary">
        {t('Back to Home')}
      </Link>
    }
  />
);

/** A workout being trained: every set of it on one page, filled in and ticked where it stands. */
export function LivePage() {
  const { id = '' } = useParams();
  const { workout, query, store, waiting } = useLiveWorkout(id);
  const onRetry = () => void query.refetch();
  useEffect(() => void prepareShell(), []);
  if (isGone(query.error)) return <Gone />;
  if (!workout)
    return query.isPending && !waiting ? (
      <PageLoader label={t('Loading workout…')} />
    ) : (
      <ErrorState error={query.error ?? query.failureReason} onRetry={onRetry} />
    );
  if (workout.completed_at !== null)
    return <Navigate to={`/progress/history/${encodeURIComponent(id)}`} replace />;
  return <Running key={id} {...{ workout, store, waiting, onRetry }} />;
}
