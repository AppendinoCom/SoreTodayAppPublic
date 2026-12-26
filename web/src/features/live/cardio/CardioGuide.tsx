import { ArrowRight, Pause, Play, Square, type LucideIcon } from 'lucide-react';
import { useMemo, useState } from 'react';
import type { LiveExercise } from '../../../api/types';
import { PART_COLOR } from '../../../cardio/labels';
import { SessionShape } from '../../../cardio/SessionShape';
import { useZoneBounds } from '../../../cardio/useZoneBounds';
import {
  isOver,
  isPaused,
  isStarted,
  type PartClock,
  type Press,
} from '../../../live/cardio/partClock';
import { resultForm } from '../../../live/cardio/resultForm';
import type { LiveSession } from '../../../live/cardio/session';
import { plannedResult, shownSession, type ShownSession } from '../../../live/cardio/shownSession';
import { cn } from '../../../ui/cn';
import { useLivePage } from '../livePageContext';
import { Segments, SegmentsToggle } from './Segments';
import { SessionDialog } from './SessionDialog';
import { useActivity } from './useActivity';
import { useSessionClock } from './useSessionClock';
import { t } from '../../../text/text';

interface ControlsProps {
  clock: PartClock;
  session: LiveSession;
  onPress: (press: Press) => void;
  onResult: () => void;
}

/** Start, pause and go on; the next part; and the end, which asks what the session came to. */
function Controls({ clock, session: { guide, isPlain }, onPress, onResult }: ControlsProps) {
  // While the workout is paused its cardio stands still with it.
  const disabled = useLivePage().workout.paused_at !== null;
  const button = (Icon: LucideIcon, label: string, onClick: () => void) => (
    <button type="button" className="btn btn-secondary" disabled={disabled} onClick={onClick}>
      <Icon size={15} aria-hidden /> {label}
    </button>
  );
  const byHand = (label: string) => (
    <button type="button" className="link min-h-9 px-1 text-[13px]" onClick={onResult}>
      {label}
    </button>
  );
  if (isOver(clock)) return byHand(t('Enter the result'));
  if (!isStarted(clock))
    return (
      <>
        {button(Play, t('Start'), () => onPress('start'))}
        {/* A plain set has its own row for that. */}
        {!isPlain && byHand(t('Enter by hand'))}
      </>
    );
  return (
    <>
      {isPaused(clock)
        ? button(Play, t('Resume'), () => onPress('resume'))
        : button(Pause, t('Pause'), () => onPress('pause'))}
      {clock.index < guide.parts.length - 1 && button(ArrowRight, t('Next'), () => onPress('next'))}
      {button(Square, t('End session'), () => {
        onPress('pause');
        onResult();
      })}
    </>
  );
}

/** The time in large, and beside it the part, what to keep to and what comes next. */
function Now({ shown: { counter, label, kind, place, lines } }: { shown: ShownSession }) {
  const title = (
    <span className="text-[15px] font-semibold">
      {kind && (
        <span
          aria-hidden
          className={cn('mr-1.5 inline-block h-2 w-2 rounded-full', PART_COLOR[kind])}
        />
      )}
      {label}
    </span>
  );
  const head = label !== '' || place !== '';
  return (
    <div className="flex flex-wrap items-center gap-x-5 gap-y-1">
      <p role="timer" className="guide-time">
        {counter}
      </p>
      {(head || lines.length > 0) && (
        <div className="min-w-0 text-[13px] tabular-nums max-sm:basis-full">
          {head && (
            <p className="flex flex-wrap items-baseline gap-x-2">
              {title}
              <span className="text-mu">{place}</span>
            </p>
          )}
          {lines.map((line, at) => (
            <p key={at} className={cn(at > 0 && 'text-mu')}>
              {line}
            </p>
          ))}
        </div>
      )}
    </div>
  );
}

/** A cardio session led part after part, in place of rows to type into. */
export function CardioGuide({
  exercise,
  session,
}: {
  exercise: LiveExercise;
  session: LiveSession;
}) {
  const { cardio, units } = useLivePage();
  const { parts } = session.guide;
  const { clock, now } = useSessionClock(exercise, session);
  const activity = useActivity(exercise);
  const bounds = useZoneBounds();
  const [asks, setAsks] = useState(false);
  const [shows, setShows] = useState(false);
  const toggle = () => setShows(!shows);
  const shape = useMemo(
    () => parts.map((part) => ({ ...part, seconds: part.estimated_seconds || 60 })),
    [parts],
  );
  const by = { bounds, style: activity.pace_style, unit: units.distance };
  return (
    <div className={session.isPlain ? 'guide-plain' : 'space-y-3 py-1'} data-testid="cardio-guide">
      {parts.length > 1 && <SessionShape parts={shape} height={28} at={clock.index} />}
      <Now shown={shownSession(session, clock, now, by)} />
      <div className="flex flex-wrap items-center gap-2">
        <Controls
          {...{ clock, session }}
          onPress={(press) => cardio.press(exercise, session, press)}
          onResult={() => setAsks(true)}
        />
        {!session.isPlain && <SegmentsToggle {...{ exercise, shows }} onToggle={toggle} />}
      </div>
      {shows && <Segments exercise={exercise} />}
      {asks && (
        <SessionDialog
          title={t('End session · {name}', { name: exercise.name ?? t('Cardio') })}
          subtitle={
            isStarted(clock) && clock.index < parts.length - 1
              ? t('Segments not reached are left out.')
              : undefined
          }
          activity={activity}
          initial={resultForm(plannedResult(session, clock, now), null, activity, units.distance)}
          onSave={(result) => cardio.save(exercise, session, result)}
          onClose={() => setAsks(false)}
        />
      )}
    </div>
  );
}
