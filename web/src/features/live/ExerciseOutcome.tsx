import { ArrowDownRight, Flag, GraduationCap, TrendingDown, TrendingUp } from 'lucide-react';
import { useState } from 'react';
import type { LiveExercise } from '../../api/types';
import { useExerciseWrites } from '../../catalog/useExercise';
import { isClosed, isComplete } from '../../live/types';
import { weeklyProgressOf, type WeeklyProgress } from '../../live/weeklyProgress';
import { formatNumber } from '../../lib/format';
import { formatWeightOf } from '../../prefs/appPrefs';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { cn } from '../../ui/cn';
import { ConfirmDialog } from '../../ui/ConfirmDialog';
import { useLivePage } from './livePageContext';
import { t } from '../../text/text';

const EASY = {
  intro: { icon: GraduationCap, text: t('Intro week') },
  deload: { icon: ArrowDownRight, text: t('Deload week') },
};

/** What is said of the change, and how: an easy week says what it is, not a step back. */
function changeOf({ kind, percent }: WeeklyProgress) {
  if (kind !== 'normal') return { ...EASY[kind], tone: 'text-mu' };
  return percent < 0
    ? { icon: TrendingDown, text: `${formatNumber(percent)}%`, tone: 'text-rd' }
    : { icon: TrendingUp, text: `+${formatNumber(percent)}%`, tone: 'text-gr' };
}

/** `+3.1% · last working set 82.5 kg, 80 kg in week 2`. */
function Progress({ progress }: { progress: WeeklyProgress }) {
  const { units } = useLivePage();
  const { icon: Icon, text, tone } = changeOf(progress);
  const weight = (kg: number) => formatWeightOf(kg, units.weight, 2);
  return (
    <span className="flex items-center gap-1.5" data-testid="weekly-progress">
      <Icon size={14} className={cn('shrink-0', tone)} aria-hidden />
      <span>
        <span className={cn('font-medium tabular-nums', tone)}>{text}</span>
        <span className="tabular-nums text-mu">
          {' · '}
          {t('last working set {now}, {before} in week {week}', {
            now: weight(progress.now),
            before: weight(progress.before),
            week: progress.week,
          })}
        </span>
      </span>
    </span>
  );
}

/** From this workout on the suggestions forget what was lifted before; then its own undo. */
function Reference({ exercise }: { exercise: LiveExercise }) {
  const { workout } = useLivePage();
  const { reference } = useExerciseWrites(exercise.exercise_id);
  const [asking, setAsking] = useState(false);
  // What it counted from before, for as long as the page is open; without it, all of it counts.
  const [before, setBefore] = useState<string | null>(null);
  const { counts_from: from } = exercise;
  const isSetHere = from !== null && Date.parse(from) >= Date.parse(workout.started_at);
  const use = () => {
    setAsking(false);
    setBefore(from);
    reference.mutate(new Date().toISOString());
  };
  return (
    <span className="flex items-center gap-1.5">
      <Flag size={14} className="shrink-0 text-mu" aria-hidden />
      {isSetHere && <span>{t('New reference')} ·</span>}
      <button
        type="button"
        className="link"
        disabled={reference.isPending}
        onClick={() => (isSetHere ? reference.mutate(before) : setAsking(true))}
      >
        {isSetHere ? t('Undo') : t('Use as new reference')}
      </button>
      <ConfirmDialog
        open={asking}
        title={t('Use today as the new reference?')}
        body={t(
          "Tips for {name} will count from today's workout on. Your older results stay in the history.",
          { name: exercise.name ?? t('this exercise') },
        )}
        confirmLabel={t('Use')}
        onConfirm={use}
        onCancel={() => setAsking(false)}
      />
    </span>
  );
}

/**
 * Under an exercise that is done: its last set against the same day a week earlier, and a new
 * start for its suggestions where it is planned and logged by weight.
 */
export function ExerciseOutcome({ exercise }: { exercise: LiveExercise }) {
  const { showProgressTips } = usePreferences().prefs;
  const progress = exercise.skipped ? null : weeklyProgressOf(exercise);
  const isDone = isComplete(exercise) && !isClosed(exercise);
  const canRefer =
    showProgressTips && isDone && exercise.slot !== null && exercise.input_mode === 'numeric';
  if (!progress && !canRefer) return null;
  return (
    <div className="-mt-1 flex flex-wrap items-center gap-x-5 gap-y-1.5 pb-4 text-[13px] lg:pb-3 lg:pl-[52px]">
      {progress && <Progress progress={progress} />}
      {canRefer && <Reference exercise={exercise} />}
    </div>
  );
}
