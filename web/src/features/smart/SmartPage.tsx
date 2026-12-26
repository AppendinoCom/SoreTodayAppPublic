import { Plus, Shuffle } from 'lucide-react';
import { useState } from 'react';
import { Navigate } from 'react-router-dom';
import type { SmartLift, SmartProposal, SmartWorkout } from '../../api/types';
import { useAuth } from '../../auth/AuthProvider';
import { useManagedByCoach } from '../../coaching/useCoaching';
import { ExercisePicker } from '../../editor/ExercisePicker';
import { useStart } from '../../live/start/startContext';
import { effortOf } from '../../prefs/effort';
import { usePreferences } from '../../prefs/PreferencesProvider';
import type { PlanNames } from '../../programs/plannedName';
import { Menu } from '../../ui/Menu';
import { PageColumns } from '../../ui/PageColumns';
import { EmptyState, ErrorState, PageHeader, PageLoader } from '../../ui/States';
import { ReadinessOffer } from '../../wellness/ReadinessOffer';
import { usePlanNames } from './usePlanNames';
import { ReplaceDrawer } from './ReplaceDrawer';
import { SmartAside } from './SmartAside';
import { AgainToday, InProgress, LaterDay } from './SmartDay';
import { SmartOptions } from './SmartOptions';
import { cardioMenu, SmartTable } from './SmartTable';
import { adviceText, basisText, heldText, shownTitle, sizeText, whyText } from './smartText';
import type { Asked } from './smartWish';
import { useSmartActions, type SmartActions } from './useSmartActions';
import { planOf, useAsked, useChanges, useProposal, type SmartChanges } from './useSmartWorkout';
import { t } from '../../text/text';

const TITLE = t('Smart workout');

/** The two buttons of the page: another workout, and beginning this one. */
function HeaderActions({
  proposal,
  changes,
  asked,
  busy,
  onAsk,
}: {
  proposal: SmartProposal;
  changes: SmartChanges;
  asked: Asked;
  /** Another workout is on its way. */
  busy: boolean;
  onAsk: (change: Partial<Asked>) => void;
}) {
  const start = useStart();
  const { workout } = changes;
  if (!start || !workout) return null;
  const { advice, today } = proposal;
  const isLater = workout.plan.day > today;
  // Begun early, a later day's workout is the one the plan has on that day.
  const sessionId = isLater ? (advice.planned?.id ?? null) : asked.item;
  const begin = async () => {
    const plan = await planOf(changes);
    if (plan) start.start({ from: 'proposal', plan, sessionId });
  };
  return (
    <>
      <button
        type="button"
        className="btn btn-secondary"
        disabled={busy}
        onClick={() => onAsk({ shuffles: asked.shuffles + 1 })}
      >
        <Shuffle size={15} aria-hidden /> {t('Shuffle')}
      </button>
      <button
        type="button"
        className="btn btn-primary"
        disabled={busy || start.starting || workout.lifts.length === 0}
        onClick={() => void begin()}
      >
        {isLater ? t('Start early') : t('Start workout')}
      </button>
    </>
  );
}

function WorkoutFooter({
  workout,
  actions,
  onAdd,
}: {
  workout: SmartWorkout;
  actions: SmartActions;
  onAdd: () => void;
}) {
  const { managed } = useManagedByCoach();
  const held = heldText(workout);
  return (
    <>
      <div className="-ml-3 mt-2 flex flex-wrap gap-1">
        <button type="button" className="btn btn-ghost" onClick={onAdd}>
          <Plus size={16} aria-hidden /> {t('Add exercise')}
        </button>
        {workout.cardio === null && (
          <Menu label={t('Add cardio')} items={cardioMenu(actions)} className="btn btn-ghost">
            <Plus size={16} aria-hidden /> {t('Add cardio')}
          </Menu>
        )}
        {!managed && workout.lifts.length > 0 && (
          <button type="button" className="btn btn-ghost" onClick={actions.save}>
            {t('Save as routine')}
          </button>
        )}
      </div>
      {held && <p className="mt-2 text-[13px] text-mu">{held}</p>}
    </>
  );
}

/** The workout: what it is, why, and its exercises. */
function WorkoutSection({
  proposal,
  workout,
  changes,
}: {
  proposal: SmartProposal;
  workout: SmartWorkout;
  changes: SmartChanges;
}) {
  const { prefs } = usePreferences();
  const actions = useSmartActions(changes);
  const [replacing, setReplacing] = useState<SmartLift | null>(null);
  const [isAdding, setIsAdding] = useState(false);
  const paired = workout.lifts.some(({ superset }) => superset !== null);
  const title = shownTitle(workout.title);
  const reason = whyText(proposal, workout);
  return (
    <section aria-label={title}>
      <h2 className="text-[22px] font-semibold leading-tight tracking-[-0.02em]">{title}</h2>
      <p className="mt-1 text-[13.5px]">{sizeText(workout)}</p>
      <p className="mt-0.5 text-[13.5px] text-mu">
        {paired
          ? t('{reason}. Lifts are paired in supersets to fit the time.', { reason })
          : reason}
      </p>
      <div className="mt-3">
        {workout.lifts.length === 0 && (
          <EmptyState
            title={t('Nothing to choose from')}
            body={t('This gym has no equipment for this focus. Try another gym or focus.')}
          />
        )}
        {(workout.lifts.length > 0 || workout.cardio) && (
          <SmartTable
            {...{ workout, actions, onReplace: setReplacing }}
            unit={prefs.weightUnit}
            effort={effortOf(prefs)}
          />
        )}
      </div>
      <WorkoutFooter {...{ workout, actions, onAdd: () => setIsAdding(true) }} />
      {replacing && (
        <ReplaceDrawer
          {...{ lift: replacing, workout }}
          onReplace={(id) => actions.replace(replacing, id)}
          onClose={() => setReplacing(null)}
        />
      )}
      <ExercisePicker
        open={isAdding}
        title={t('Add exercise')}
        onClose={() => setIsAdding(false)}
        onPick={({ id }) => {
          setIsAdding(false);
          actions.add(id);
        }}
      />
    </section>
  );
}

interface LoadedProps {
  proposal: SmartProposal;
  changes: SmartChanges;
  asked: Asked;
  busy: boolean;
  onAsk: (change: Partial<Asked>) => void;
}

/** The day the workout is for, said over it. */
function DayLine(
  props: Pick<LoadedProps, 'proposal' | 'onAsk'> & {
    names: PlanNames;
    isShown: boolean;
    onShow: (isShown: boolean) => void;
  },
) {
  const { proposal, names, onAsk } = props;
  if (proposal.again_today) return <AgainToday proposal={proposal} onAsk={onAsk} />;
  if (proposal.advice.day > proposal.today) return <LaterDay {...props} />;
  return (
    <p className="text-[13.5px] text-mu">
      {adviceText(proposal, names.catalogue)} {basisText(proposal)}
    </p>
  );
}

function Loaded({ proposal, changes, asked, busy, onAsk }: LoadedProps) {
  const names = usePlanNames();
  const [isShown, setShown] = useState(false);
  const { workout } = changes;
  const running = proposal.advice.workout_id;
  // A workout for a later day is only looked at when asked for.
  const isCovered = !proposal.again_today && proposal.advice.day > proposal.today;
  const isOpen = workout !== null && (!isCovered || isShown);
  return (
    <>
      <PageHeader
        title={TITLE}
        actions={isOpen && <HeaderActions {...{ proposal, changes, asked, busy, onAsk }} />}
      />
      {running !== null && <InProgress workoutId={running} />}
      {workout !== null && (
        <div className="space-y-4" aria-busy={busy}>
          <DayLine {...{ proposal, names, onAsk, isShown, onShow: setShown }} />
          {isOpen && (
            <>
              {!isCovered && <ReadinessOffer session={TITLE} smart />}
              <SmartOptions {...{ asked, proposal, onAsk }} />
              <PageColumns
                main={<WorkoutSection {...{ proposal, workout, changes }} />}
                aside={<SmartAside {...{ proposal, workout, names, asked, onAsk }} />}
              />
            </>
          )}
        </div>
      )}
    </>
  );
}

function Smart() {
  const { asked, ask } = useAsked();
  const { data, isError, error, isPlaceholderData, refetch } = useProposal(asked);
  const changes = useChanges(data?.proposal.workout ?? null, data?.key ?? '');
  if (data)
    return (
      <Loaded
        proposal={data.proposal}
        busy={isPlaceholderData}
        {...{ changes, asked, onAsk: ask }}
      />
    );
  return (
    <>
      <PageHeader title={TITLE} />
      {isError ? (
        <ErrorState error={error} onRetry={() => void refetch()} />
      ) : (
        <PageLoader label={t('Putting your workout together…')} />
      )}
    </>
  );
}

/** A workout put together for today: the lifter's own, never a client's. */
export function SmartPage() {
  const { activeClient } = useAuth();
  return activeClient === null ? <Smart /> : <Navigate to="/workouts/plan" replace />;
}
