import type { LiveExercise } from '../../../api/types';
import { askedLines, progressText } from '../../../live/progress';
import { isClosed, isComplete } from '../../../live/types';
import { cn } from '../../../ui/cn';
import { Section } from '../../../ui/Section';
import { useLivePage } from '../livePageContext';
import { t } from '../../../text/text';

const doneOf = (exercise: LiveExercise): string => {
  const counted = askedLines(exercise);
  const done = counted.filter((line) => line.logged !== null).length;
  return exercise.skipped ? t('Skipped') : `${done}/${counted.length}`;
};

/** Every exercise of the workout and how far it is; a press goes to it. */
export function Outline() {
  const { workout, chosen, choose, show } = useLivePage();
  return (
    <Section title={t('Exercises')} meta={progressText(workout)}>
      <ol className="pt-1">
        {workout.exercises.map((exercise) => (
          <li key={exercise.key}>
            <button
              type="button"
              aria-current={exercise.key === chosen ? 'true' : undefined}
              className={cn(
                'flex min-h-8 w-full items-center gap-3 rounded-control px-2 -mx-2 text-left text-[13px] hover:bg-hover',
                (isClosed(exercise) || isComplete(exercise)) && 'text-mu',
                exercise.key === chosen && 'font-semibold text-tx',
              )}
              onClick={() => {
                choose(exercise.key);
                show(exercise.key);
              }}
            >
              <span className="min-w-0 flex-1 truncate">{exercise.name ?? t('Exercise')}</span>
              <span className="shrink-0 font-normal tabular-nums text-mu">{doneOf(exercise)}</span>
            </button>
          </li>
        ))}
      </ol>
    </Section>
  );
}
