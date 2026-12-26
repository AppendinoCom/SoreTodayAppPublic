import { Dumbbell, StickyNote } from 'lucide-react';
import { useMemo, useState, type SyntheticEvent } from 'react';
import type { LiveExercise } from '../../api/types';
import { ExerciseThumb, useHasMovement } from '../../catalog/ExercisePicture';
import { useEditOwnExercise } from '../../catalog/useEditOwnExercise';
import { useExerciseCatalog } from '../../catalog/useExerciseCatalog';
import { isSession, sessionOf } from '../../live/cardio/session';
import { manualRest } from '../../live/rest/restRules';
import { columnsOf } from '../../live/sets/setEntry';
import { doneText, restText } from '../../live/sets/setText';
import { askedLines } from '../../live/progress';
import { lastTimeText, planStandingOf } from '../../live/standing';
import { countedLines, currentLine, isClosed, isComplete } from '../../live/types';
import { cn } from '../../ui/cn';
import { isOfMenu, Menu } from '../../ui/Menu';
import { Status } from '../../ui/Status';
import { useDesktop } from '../../ui/useDesktop';
import { CardioGuide } from './cardio/CardioGuide';
import { SessionDone } from './cardio/SessionDone';
import { Questions, useExerciseItems, type Question } from './ExerciseMenu';
import { ExerciseNotice } from './ExerciseNotice';
import { ExerciseOutcome } from './ExerciseOutcome';
import { blockId, useLivePage } from './livePageContext';
import { SetHeads, SetTable } from './rows/SetTable';
import { supersetName } from './supersets';
import { t } from '../../text/text';

/** What a closed exercise came to, in one line. */
function ClosedLine({ exercise }: { exercise: LiveExercise }) {
  const { units, training } = useLivePage();
  const done = countedLines(exercise).flatMap((line) =>
    line.logged ? [doneText(line.logged, exercise, units)] : [],
  );
  return (
    <div className="flex min-h-10 flex-wrap items-center gap-x-3 gap-y-1 pl-[52px] text-sm lg:text-[13px]">
      <Status tone={exercise.skipped ? 'quiet' : 'ok'}>
        {exercise.skipped ? t('Skipped') : t('Completed')}
      </Status>
      {done.length > 0 && <span className="tabular-nums text-mu">{done.join(', ')}</span>}
      <button type="button" className="link" onClick={() => training.reopen(exercise)}>
        {exercise.skipped ? t('Do it after all') : t('Reopen exercise')}
      </button>
    </div>
  );
}

/** Completing an exercise with sets left: offered once something in it was done. */
function EarlyEnd({ exercise, className }: { exercise: LiveExercise; className?: string }) {
  const { training } = useLivePage();
  if (isClosed(exercise) || isComplete(exercise) || !training.canComplete(exercise)) return null;
  // A cardio session has an end of its own.
  if (isSession(exercise)) return null;
  return (
    <button
      type="button"
      className={cn('set-add', className)}
      onClick={() => training.complete(exercise)}
    >
      {t('Complete exercise')}
    </button>
  );
}

const setsText = (done: number, total: number): string =>
  t('{total, plural, one{{done} of {total} set} other{{done} of {total} sets}}', { done, total });

const segmentsText = (done: number, total: number): string =>
  t('{total, plural, one{{done} of {total} segment} other{{done} of {total} segments}}', {
    done,
    total,
  });

/** `Alternative · 1 of 3 sets · rest 2 min`, then what the width has room for. */
function factsOf(exercise: LiveExercise, standing: string | null, more: string | null): string {
  const counted = askedLines(exercise);
  const done = counted.filter((line) => line.logged !== null).length;
  const rests = exercise.lines.some((line) => typeof line.planned?.rest === 'number');
  return [
    standing,
    isSession(exercise) ? segmentsText(done, counted.length) : setsText(done, counted.length),
    rests && t('rest {rest}', { rest: restText(manualRest(exercise).seconds) }),
    more,
  ]
    .filter(Boolean)
    .join(' · ');
}

function PlatesButton({ exercise }: { exercise: LiveExercise }) {
  const { openPlates, hasPlates } = useLivePage();
  const line = currentLine(exercise) ?? countedLines(exercise).at(-1);
  if (!hasPlates(exercise) || !line || isClosed(exercise)) return null;
  return (
    <button
      type="button"
      className="set-plates"
      aria-label={t('Plates for {name}', { name: exercise.name ?? t('the exercise') })}
      onClick={() => openPlates(exercise, line)}
    >
      <Dumbbell size={15} aria-hidden /> <span className="hidden lg:inline">{t('Plates')}</span>
    </button>
  );
}

function BlockHead({
  exercise,
  onAsk,
}: {
  exercise: LiveExercise;
  onAsk: (question: Question) => void;
}) {
  const { workout, units, openMovement } = useLivePage();
  const isDesktop = useDesktop();
  const known = useExerciseCatalog().byId.get(exercise.exercise_id);
  const canShow = useHasMovement(known);
  const edit = useEditOwnExercise(exercise.exercise_id);
  const items = useExerciseItems(exercise, onAsk, edit.items);
  const superset = supersetName(workout.exercises, exercise);
  const standing = planStandingOf(exercise, workout);
  const lastTime = isClosed(exercise) ? null : lastTimeText(exercise);
  const name = exercise.name ?? t('Exercise');
  return (
    <header className="relative flex items-center gap-3 py-2 lg:items-start">
      {known && (
        <button
          type="button"
          className="shrink-0"
          aria-label={t('Show the movement of {name}', { name })}
          disabled={!canShow}
          onClick={() => openMovement(exercise)}
        >
          <ExerciseThumb exercise={known} className="h-10 w-10" />
        </button>
      )}
      <div className="min-w-0 flex-1">
        <div className="flex items-center gap-1.5 lg:h-6">
          <h2 className="min-w-0 truncate text-[17px] font-semibold leading-snug lg:text-[15px]">
            {name}
          </h2>
          {isDesktop && superset && (
            <span className="ml-1 shrink-0 text-[13px] text-mu">{superset}</span>
          )}
          <PlatesButton exercise={exercise} />
          {/* The line below ends where the columns of the sets begin. */}
          {isDesktop && lastTime && (
            <span className="ml-1 truncate text-[13px] tabular-nums text-mu">{lastTime}</span>
          )}
          {isDesktop && <EarlyEnd exercise={exercise} className="ml-auto shrink-0" />}
        </div>
        <p className="truncate text-[13px] tabular-nums text-mu">
          {factsOf(exercise, standing, isDesktop ? null : superset)}
        </p>
        {!isDesktop && lastTime && (
          <p className="truncate text-[13px] tabular-nums text-mu">{lastTime}</p>
        )}
      </div>
      <Menu label={t('Options of {name}', { name })} items={items} />
      {edit.dialog}
      {isDesktop && !isClosed(exercise) && !isSession(exercise) && (
        <SetHeads columns={columnsOf(exercise, units)} />
      )}
    </header>
  );
}

/** The plan's cue and the lifter's first note on the exercise; the note opens them all. */
function Cues({ exercise }: { exercise: LiveExercise }) {
  const { openNotes } = useLivePage();
  const cue = exercise.slot?.note;
  const [own] = exercise.notes;
  if (isClosed(exercise)) return null;
  return (
    <>
      {typeof cue === 'string' && cue.trim() !== '' && (
        <p className="mb-1 max-w-3xl whitespace-pre-line text-[13px] text-mu lg:pl-[52px]">{cue}</p>
      )}
      {own && (
        <button
          type="button"
          className="mb-1 flex max-w-3xl items-start gap-1.5 py-1 text-left text-[13px] lg:ml-[52px]"
          aria-label={t('Notes on {name}', { name: exercise.name ?? t('the exercise') })}
          data-testid="own-note"
          onClick={() => openNotes(exercise)}
        >
          <StickyNote size={14} className="mt-0.5 shrink-0 text-mu" aria-hidden />
          <span className="line-clamp-2 break-words">{own.text}</span>
          {exercise.notes.length > 1 && (
            <span className="shrink-0 text-mu">+{exercise.notes.length - 1}</span>
          )}
        </button>
      )}
    </>
  );
}

/** What there is to do in the exercise, or what was done: a cardio session is led, sets are typed. */
function Work({ exercise }: { exercise: LiveExercise }) {
  const isDesktop = useDesktop();
  const session = useMemo(() => sessionOf(exercise), [exercise]);
  const isDone = isSession(exercise) && session === null && !exercise.skipped;
  const wrap = 'pb-4 lg:pb-3 lg:pl-[52px]';
  if (isDone && exercise.lines.some((line) => line.logged !== null))
    return (
      <div className="pl-[52px]">
        <SessionDone exercise={exercise} />
      </div>
    );
  if (isClosed(exercise)) return <ClosedLine exercise={exercise} />;
  if (session && !session.isPlain)
    return (
      <div className={wrap}>
        <CardioGuide exercise={exercise} session={session} />
      </div>
    );
  return (
    <div className={wrap}>
      <SetTable exercise={exercise} after={isDesktop ? null : <EarlyEnd exercise={exercise} />} />
      {session && <CardioGuide exercise={exercise} session={session} />}
    </div>
  );
}

/** An exercise of the workout with all its sets, ready to be filled in. */
export function ExerciseBlock({ exercise }: { exercise: LiveExercise }) {
  const { choose } = useLivePage();
  const [question, setQuestion] = useState<Question>(null);
  const work = ({ target }: SyntheticEvent) => {
    if (!isOfMenu(target)) choose(exercise.key);
  };
  return (
    <section
      id={blockId(exercise.key)}
      aria-label={exercise.name ?? t('Exercise')}
      data-testid="live-exercise"
      className="scroll-mt-20 border-t border-line first:border-t-0"
    >
      <BlockHead exercise={exercise} onAsk={setQuestion} />
      <ExerciseNotice exercise={exercise} />
      <Cues exercise={exercise} />
      {/* Working in it makes it the exercise the lifter is at; opening a menu does not. */}
      <div onFocusCapture={work} onPointerDownCapture={work}>
        <Work exercise={exercise} />
      </div>
      <ExerciseOutcome exercise={exercise} />
      <Questions exercise={exercise} question={question} onClose={() => setQuestion(null)} />
    </section>
  );
}
