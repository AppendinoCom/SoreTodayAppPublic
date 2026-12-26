import { FocusChoices } from '../../prefs/FocusChoices';
import { DAYS, EXPERIENCE, GOAL, PLACE, type Question } from './questions';
import { OptionList, OptionRow, StepPage } from './SetupFrame';
import type { Setup } from './useSetup';
import { t } from '../../text/text';

/** What every step says about its place among the others. */
export const placeOf = ({ number, count, back }: Setup) => ({ number, count, onBack: back });

export function FocusStep({ setup }: { setup: Setup }) {
  const { focus, setFocus, focusAnswer, next } = setup;
  const wellness = focus?.wellness ?? false;
  return (
    <StepPage
      {...placeOf(setup)}
      title={t('What do you want from Sore Today?')}
      hint={t('You can change this any time in your settings.')}
      onSkip={null}
      action={
        <button
          type="button"
          className="btn btn-primary"
          disabled={focusAnswer === null}
          onClick={() => focusAnswer && next?.(focusAnswer)}
        >
          {t('Continue')}
        </button>
      }
    >
      <FocusChoices
        choice={focus}
        from={null}
        onPick={(picked) => setFocus({ focus: picked, wellness })}
        onWellness={(on) => setFocus({ focus: 'workouts', wellness: on })}
      />
    </StepPage>
  );
}

function QuestionPage<T extends string | number>({
  setup,
  question,
  answer,
  busy,
  onAnswer,
}: {
  setup: Setup;
  question: Question<T>;
  answer: T | null;
  busy: boolean;
  /** Keeps the answer; the next question comes once it is kept. */
  onAnswer: (value: T) => Promise<unknown>;
}) {
  const next = setup.next;
  return (
    <StepPage
      {...placeOf(setup)}
      title={question.title}
      hint={question.hint}
      onSkip={next && (() => next())}
    >
      <OptionList>
        {question.options.map(({ value, label, hint }) => (
          <OptionRow
            key={value}
            label={label}
            hint={hint}
            selected={value === answer}
            disabled={busy}
            // A failed answer was already told about: the question stays.
            onSelect={() =>
              void onAnswer(value).then(
                () => next?.(),
                () => undefined,
              )
            }
          />
        ))}
      </OptionList>
    </StepPage>
  );
}

export function GoalStep({ setup }: { setup: Setup }) {
  const { profile, save } = setup.answers;
  return (
    <QuestionPage
      setup={setup}
      question={GOAL}
      answer={profile?.goal ?? null}
      busy={save.isPending}
      onAnswer={(goal) => save.mutateAsync({ goal })}
    />
  );
}

export function ExperienceStep({ setup }: { setup: Setup }) {
  const { profile, save } = setup.answers;
  return (
    <QuestionPage
      setup={setup}
      question={EXPERIENCE}
      answer={profile?.level ?? null}
      busy={save.isPending}
      onAnswer={(level) => save.mutateAsync({ level })}
    />
  );
}

export function DaysStep({ setup }: { setup: Setup }) {
  const { profile, save } = setup.answers;
  return (
    <QuestionPage
      setup={setup}
      question={DAYS}
      answer={profile?.days_per_week ?? null}
      busy={save.isPending}
      onAnswer={(days) => save.mutateAsync({ days_per_week: days })}
    />
  );
}

export function PlaceStep({ setup }: { setup: Setup }) {
  const { place, pick, busy } = setup.place;
  return <QuestionPage setup={setup} question={PLACE} answer={place} busy={busy} onAnswer={pick} />;
}
