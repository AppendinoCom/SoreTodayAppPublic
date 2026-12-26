import { ArrowLeft, ArrowUpDown, CloudOff, Pause, Play, RotateCcw, Trash2 } from 'lucide-react';
import { useSyncExternalStore } from 'react';
import { Link } from 'react-router-dom';
import { weekName, type PlanUnit } from '../../editor/planUnit';
import { usePlanUnit } from '../../programs/useProgramDocuments';
import type { LiveWorkout } from '../../api/types';
import { formatClock } from '../../lib/format';
import type { Outbox } from '../../live/outbox/outbox';
import { progressText, shortProgressText } from '../../live/progress';
import { leadsCardio } from '../../live/cardio/session';
import { workoutTitle } from '../../live/standing';
import { useTrainedSeconds } from '../../live/useLiveWorkout';
import { Menu } from '../../ui/Menu';
import { NoticeLine } from '../../ui/NoticeLine';
import { PageHeader } from '../../ui/States';
import { Status } from '../../ui/Status';
import { useTopBarSlot } from '../../ui/TopBar';
import { t } from '../../text/text';

interface LiveHeaderProps {
  workout: LiveWorkout;
  outbox: Outbox;
  busy: boolean;
  onPause: () => void;
  onReorder: () => void;
  onReset: () => void;
  onDiscard: () => void;
  onFinish: () => void;
}

/** The time trained; still while the workout is paused. */
function Clock({ workout }: { workout: LiveWorkout }) {
  const seconds = useTrainedSeconds(workout);
  return <span className="tabular-nums">{formatClock(seconds)}</span>;
}

const planLine = ({ program_name: program, week_number: week }: LiveWorkout, unit: PlanUnit) =>
  [week !== null && weekName(unit, week), program].filter(Boolean).join(' · ');

const unsavedText = (count: number): string =>
  t('{count, plural, one{{count} unsaved} other{{count} unsaved}}', { count });
const notSavedText = (count: number): string =>
  t('{count, plural, one{{count} not saved yet} other{{count} not saved yet}}', { count });

/** Whether everything the lifter did has reached the server. */
function SaveState({ outbox, short = false }: { outbox: Outbox; short?: boolean }) {
  const { changes, status } = useSyncExternalStore(outbox.subscribe, outbox.snapshot);
  if (status === 'retrying')
    return (
      <Status tone="warn">
        {short ? unsavedText(changes.length) : notSavedText(changes.length)}
      </Status>
    );
  return <Status tone="quiet">{changes.length > 0 ? t('Saving…') : t('Saved')}</Status>;
}

interface WaitingLineProps {
  outbox: Outbox;
  /** The workout itself could not be read either. */
  waiting: boolean;
  onRetry: () => void;
}

const unsentText = (count: number): string =>
  t(
    '{count, plural, one{{count} change is not saved yet. Kept in this browser and sent as soon as the server answers.} other{{count} changes are not saved yet. Kept in this browser and sent as soon as the server answers.}}',
    { count },
  );

/** Said over the sets while the server cannot be reached; nothing is lost meanwhile. */
export function WaitingLine({ outbox, waiting, onRetry }: WaitingLineProps) {
  const { changes, status } = useSyncExternalStore(outbox.subscribe, outbox.snapshot);
  const isUnsent = changes.length > 0 && (waiting || status === 'retrying');
  if (!isUnsent && !waiting) return null;
  return (
    <NoticeLine
      icon={CloudOff}
      tone="warn"
      ruled
      className="mb-2"
      actions={
        <button
          type="button"
          className="link"
          onClick={() => {
            outbox.retry();
            onRetry();
          }}
        >
          {t('Try now')}
        </button>
      }
    >
      {waiting && `${t('Waiting for a connection.')} `}
      {isUnsent
        ? unsentText(changes.length)
        : t('Go on training: what you log is kept in this browser until then.')}
    </NoticeLine>
  );
}

function OptionsMenu({ workout, busy, onPause, onReorder, onReset, onDiscard }: LiveHeaderProps) {
  const pause = {
    ...{ label: t('Pause workout'), icon: <Pause size={14} />, disabled: busy },
    onSelect: onPause,
  };
  return (
    <Menu
      label={t('Options of the workout')}
      items={[
        ...(leadsCardio(workout) && workout.paused_at === null ? [pause] : []),
        { label: t('Reorder exercises'), icon: <ArrowUpDown size={14} />, onSelect: onReorder },
        {
          ...{ label: t('Reset workout'), icon: <RotateCcw size={14} />, ruled: true },
          onSelect: onReset,
        },
        {
          ...{ label: t('Discard workout'), icon: <Trash2 size={14} />, danger: true },
          onSelect: onDiscard,
        },
      ]}
    />
  );
}

/** Beside a cardio session with a Pause of its own, pausing the workout is in the menu. */
function PauseButton({ workout, busy, onPause }: LiveHeaderProps) {
  const paused = workout.paused_at !== null;
  if (!paused && leadsCardio(workout)) return null;
  const label = paused ? t('Resume') : t('Pause');
  const Icon = paused ? Play : Pause;
  return (
    <button
      type="button"
      className="btn btn-secondary max-lg:btn-icon"
      aria-label={label}
      disabled={busy}
      onClick={onPause}
    >
      <Icon size={15} aria-hidden /> <span className="hidden lg:inline">{label}</span>
    </button>
  );
}

const FinishButton = ({ workout, busy, onFinish }: LiveHeaderProps) => (
  <button type="button" className="btn btn-primary shrink-0" disabled={busy} onClick={onFinish}>
    {leadsCardio(workout) ? t('Finish workout') : t('Finish')}
  </button>
);

/** On the phone the name, the time and Finish stay in sight over the sets. */
function PhoneHeader(props: LiveHeaderProps) {
  const { workout, outbox } = props;
  const progress = shortProgressText(workout);
  return (
    <header className="sticky top-0 z-20 -mx-4 -mt-6 mb-3 flex items-center gap-2 border-b border-line bg-page px-4 py-2 sm:-mx-6 sm:px-6">
      <Link to="/" className="btn btn-ghost btn-icon -ml-2" aria-label={t('Back to Home')}>
        <ArrowLeft size={18} />
      </Link>
      <div className="min-w-0 flex-1">
        <h1 className="truncate text-[15px] font-semibold leading-tight">
          {workoutTitle(workout)}
        </h1>
        {/* What does not fit whole wraps out of sight; what is not saved is said over the sets. */}
        <p className="flex h-4 flex-wrap items-center gap-x-2 overflow-hidden text-xs text-mu">
          <Clock workout={workout} />
          {progress && <span className="tabular-nums">{progress}</span>}
          <SaveState outbox={outbox} short />
        </p>
      </div>
      <PauseButton {...props} />
      <OptionsMenu {...props} />
      <FinishButton {...props} />
    </header>
  );
}

export function LiveHeader(props: LiveHeaderProps) {
  const { workout, outbox } = props;
  const isDesktop = useTopBarSlot() !== null;
  const unit = usePlanUnit(workout.program_id);
  if (!isDesktop) return <PhoneHeader {...props} />;
  const progress = progressText(workout);
  return (
    <PageHeader
      title={workoutTitle(workout)}
      desktopMeta={planLine(workout, unit)}
      actions={
        <>
          <SaveState outbox={outbox} />
          <span className="px-2 text-[13px] text-mu">
            <span className="font-semibold text-tx">
              <Clock workout={workout} />
            </span>
            {progress && <span className="tabular-nums"> · {progress}</span>}
          </span>
          <OptionsMenu {...props} />
          <PauseButton {...props} />
          <FinishButton {...props} />
        </>
      }
    />
  );
}
