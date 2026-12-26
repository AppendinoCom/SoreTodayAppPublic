import { Volume2, VolumeX } from 'lucide-react';
import type { LiveWorkout } from '../../api/types';
import { formatClock } from '../../lib/format';
import { useLive } from '../../live/liveContext';
import type { RestKind } from '../../live/rest/restRules';
import { turnTimerSound, useTimerBeep } from '../../live/rest/timerSound';
import { useRestLeft } from '../../live/rest/useRest';
import { doneText, setName, targetText, type SetUnits } from '../../live/sets/setText';
import { activeExercise, currentLine } from '../../live/types';
import { usePreferences } from '../../prefs/PreferencesProvider';
import { inSentence, t, tc } from '../../text/text';

const TITLE: Record<RestKind, string> = {
  warmup: t('Warm-up rest'),
  set: tc('pause', 'Rest'),
  superset: t('Superset rest'),
  manual: tc('pause', 'Rest'),
};
const STEP = 15;

/** What comes after the rest: "Bench press, set 3 · 6-8". */
function nextUp(workout: LiveWorkout, chosen: string | null, units: SetUnits): string | null {
  const at = workout.exercises.find((each) => each.key === chosen);
  const exercise = at && currentLine(at) ? at : activeExercise(workout);
  const line = exercise && currentLine(exercise);
  if (!exercise || !line) return null;
  const goal =
    targetText(line, units) || (line.previous && doneText(line.previous, exercise, units));
  const name = `${exercise.name ?? t('Exercise')}, ${inSentence(setName(line, exercise.lines))}`;
  return [name, goal].filter(Boolean).join(' · ');
}

/** Silences the rest here, or lets it sound again. */
function SoundButton() {
  const isOn = useTimerBeep(usePreferences().prefs.timerBeep) !== 'off';
  const Icon = isOn ? Volume2 : VolumeX;
  const what = isOn ? t('Turn the timer sound off') : t('Turn the timer sound on');
  return (
    <button
      type="button"
      className="btn-icon grid min-w-9 place-items-center text-mu hover:text-tx"
      aria-label={what}
      title={what}
      onClick={() => turnTimerSound(!isOn)}
    >
      <Icon size={17} aria-hidden />
    </button>
  );
}

/** The rest between sets, at the foot of the window: what is left, longer, shorter, over. */
export function RestBar({
  workout,
  chosen,
  units,
}: {
  workout: LiveWorkout;
  chosen: string | null;
  units: SetUnits;
}) {
  const { rest } = useLive();
  const { timer, left, progress } = useRestLeft(rest);
  if (timer?.workoutId !== workout.id) return null;
  const next = nextUp(workout, chosen, units);
  return (
    <section aria-label={TITLE[timer.kind]} data-testid="rest-bar" className="rest-bar">
      <span
        aria-hidden
        className="rest-progress"
        style={{ transform: `scaleX(${1 - progress})` }}
      />
      <p className="shrink-0">
        <span className="block text-xs text-mu">{TITLE[timer.kind]}</span>
        <span role="timer" className="block text-2xl font-semibold leading-tight tabular-nums">
          {formatClock(left)}
        </span>
      </p>
      {next && (
        <p className="hidden min-w-0 truncate text-[13px] text-mu sm:block">
          {t('Next')} <span className="text-tx">{next}</span>
        </p>
      )}
      <div className="ml-auto flex shrink-0 items-center gap-1.5">
        <SoundButton />
        <button type="button" className="btn btn-secondary" onClick={() => rest.shift(-STEP)}>
          {t('{seconds} s', { seconds: `−${STEP}` })}
        </button>
        <button type="button" className="btn btn-secondary" onClick={() => rest.shift(STEP)}>
          {t('{seconds} s', { seconds: `+${STEP}` })}
        </button>
        <button type="button" className="btn btn-secondary" onClick={() => rest.skip()}>
          {t('Skip')}
        </button>
      </div>
    </section>
  );
}
