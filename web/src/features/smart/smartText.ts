import { activityName } from '../../cardio/activityName';
import type { SmartLift, SmartProposal, SmartWorkout } from '../../api/types';
import type { CardioCatalogue } from '../../cardio/types';
import { addDays, formatMinutes, formatMonthDay, formatWeekday } from '../../lib/format';
import { muscleWord } from '../../catalog/filterWords';
import { formatWeightOf, type WeightUnit } from '../../prefs/appPrefs';
import { effortText, type EffortShown } from '../../prefs/effort';
import { plannedName, type PlanNames } from '../../programs/plannedName';
import { FOCUS_LABEL, FOCUS_NAME, isFocus } from '../../smart/smartPath';
import { countOfExercises, countOfSets } from '../../text/counts';
import { andList } from '../../text/lists';
import { asStart, inSentence, t } from '../../text/text';

/** The words of the Smart workout, the app's own (`smart_*.dart`). */

type Advice = SmartProposal['advice'];
type Done = Advice['done_today'][number];
type Planned = SmartProposal['ahead']['planned'][number];
type Cardio = NonNullable<SmartWorkout['cardio']>;

const daysTo = (day: string, today: string): number =>
  Math.round((Date.parse(day) - Date.parse(today)) / 86_400_000);

/** A day in a sentence: `today`, `tomorrow`, `Friday`, further away `Dec 31`. */
export function dayWord(day: string, today: string): string {
  if (day <= today) return t('today');
  if (day === addDays(today, 1)) return t('tomorrow');
  return daysTo(day, today) < 7 ? formatWeekday(day) : formatMonthDay(day);
}

/** When something is planned: `tomorrow`, `on Friday`, `in 10 days`. */
export function whenText(day: string, today: string): string {
  const days = daysTo(day, today);
  if (days <= 0) return t('today');
  if (days === 1) return t('tomorrow');
  return days < 7
    ? t('on {weekday}', { weekday: formatWeekday(day) })
    : t('in {days, plural, one{{days} day} other{{days} days}}', { days });
}

export const plannedTitle = ({ document, kind }: Planned, names: PlanNames): string =>
  plannedName(document, names) ?? (kind === 'cardio' ? t('Cardio') : t('Workout'));

/** What was done today in a sentence: `Upper`, `run`; null for lifting without a name. */
function doneName(
  { kind, name, modality }: Done,
  catalogue: CardioCatalogue | undefined,
): string | null {
  if (kind === 'lifting') return name;
  const activity = catalogue?.activities.find(({ id }) => id === modality);
  return inSentence(activity ? activityName(activity) : (name ?? t('Cardio')));
}

export const doneNames = (done: readonly Done[], catalogue: CardioCatalogue | undefined): string =>
  andList([
    ...new Set(done.map((each) => doneName(each, catalogue)).filter((name) => name !== null)),
  ]);

/** Why the workout is for the day it is for. */
export function adviceText(
  { advice, today }: Pick<SmartProposal, 'advice' | 'today'>,
  catalogue: CardioCatalogue | undefined,
): string {
  const when = dayWord(advice.day, today);
  const { done_today: done } = advice;
  const lifted = done.filter(({ kind }) => kind === 'lifting');
  switch (advice.reason) {
    case 'inProgress':
      return t('A workout is in progress. Finish it before you start another one.');
    case 'nothingYet':
      return t("For today: you haven't lifted yet today.");
    case 'plannedToday':
      return t("For today: it's on today's plan.");
    case 'doneToday': {
      const workouts = doneNames(lifted, catalogue);
      return workouts
        ? t('For {when}: you already trained {workouts} today.', { when, workouts })
        : t('For {when}: you already trained today.', { when });
    }
    case 'trainedToday': {
      const covering = done.filter(({ covers_day: covers }) => covers);
      return t("For {when}: today's {workouts} already counts as today's training.", {
        when,
        workouts: doneNames(covering, catalogue),
      });
    }
  }
}

/** The title of a workout as shown: the API has the day of the split or the muscles in English. */
export function shownTitle(title: string): string {
  const focus = Object.keys(FOCUS_NAME)
    .filter(isFocus)
    .find((each) => FOCUS_NAME[each] === title);
  return focus ? FOCUS_LABEL[focus] : title.split(', ').map(muscleWord).join(', ');
}

/** What was chosen and why: the first line under the name of the workout. */
export function whyText(proposal: SmartProposal, workout: SmartWorkout): string {
  const { focus, muscles } = proposal;
  if (muscles.length > 0) return t('The muscles you picked');
  const title = inSentence(shownTitle(workout.title));
  if (focus !== null) return t('Your {title} day', { title });
  return t('Recommended {title}: fresh muscles with the most left to do this week', {
    title,
  });
}

/** `6 exercises · 18 sets (was 22) · about 52 of 60 min`. */
export function sizeText(workout: SmartWorkout): string {
  const { lifts, work_sets: sets, work_sets_before: before, plan } = workout;
  return [
    countOfExercises(lifts.length),
    before > sets
      ? t('{sets, plural, one{{sets} set} other{{sets} sets}} (was {before})', { sets, before })
      : countOfSets(sets),
    t('about {estimated} of {available} min', {
      estimated: workout.estimated_minutes,
      available: plan.minutes,
    }),
  ].join(' · ');
}

const LOAD_SOURCE: Record<NonNullable<SmartLift['load']>['source'], string> = {
  progression: t('next step'),
  estimatedMax: t('from your best set'),
  related: t('from a similar lift'),
  starter: t('first time, start light'),
};

export const loadText = ({ load }: SmartLift, unit: WeightUnit) =>
  load && { weight: formatWeightOf(load.kilograms, unit, 2), source: LOAD_SOURCE[load.source] };

export const warmupsText = ({ warmup_sets: warmups }: SmartLift): string | null =>
  warmups > 0
    ? t('{count, plural, one{{count} warm-up} other{{count} warm-ups}}', { count: warmups })
    : null;

/** `3 × 8-12 · RIR 2 · 2 warm-ups`, for a row without columns. */
export function setsText(lift: SmartLift, effort: EffortShown): string {
  const { work_sets: sets, reps, rir } = lift;
  return [
    reps === null ? countOfSets(sets) : `${sets} × ${reps}`,
    rir !== null && effort !== null && effortText(rir, effort),
    warmupsText(lift),
  ]
    .filter(Boolean)
    .join(' · ');
}

const CARDIO: Record<Cardio['placement'], { title: string; line: (minutes: string) => string }> = {
  warmUp: { title: t('Warm-up cardio'), line: (time) => t('{time} easy before lifting', { time }) },
  finisher: { title: t('Conditioning'), line: (time) => t('{time} of cardio to finish', { time }) },
  zone2: {
    title: t('Zone 2 block'),
    line: (time) => t('{time} easy in zone 2 to finish', { time }),
  },
};

export function cardioText({ placement, minutes, name, before }: Cardio) {
  const { title, line } = CARDIO[placement];
  const now = line(formatMinutes(minutes));
  const then = before?.minutes ?? minutes;
  return {
    ...{ title, name },
    line: then === minutes ? now : t('{now} (was {minutes} min)', { now, minutes: then }),
  };
}

/** What the day's Readiness answer changed; null for a workout as usual. */
export function readinessText({ plan, cardio }: SmartWorkout): string | null {
  const { readiness } = plan;
  if (readiness === null) return null;
  const changed =
    readiness.level === 'hold'
      ? t('same weights as last time')
      : cardio?.before
        ? t('fewer sets, no added weight, easy cardio')
        : t('fewer sets, no added weight');
  return readiness.score === null
    ? t('{changes}: your answer for today', { changes: asStart(changed) })
    : t('Readiness {score}: {changes}', { score: readiness.score, changes: changed });
}

/** Names the lifts whose next step waits for a better day; null when none does. */
export function heldText({ lifts }: SmartWorkout): string | null {
  const names = lifts.filter(({ load }) => load?.is_held).map(({ name }) => name);
  if (names.length === 0) return null;
  return t("The progression asked for more on {exercises}; last time's weights stay today.", {
    exercises: andList(names),
  });
}

const AHEAD: Record<
  NonNullable<SmartProposal['ahead']['change']>['kind'],
  (what: string, when: string) => string
> = {
  taper: (what, when) => t('Fewer sets before your race: {what} {when}', { what, when }),
  harder: (_, when) => t('A little more today: rest day {when}', { when }),
  lighterUpper: (what, when) => t('Lighter on the upper body: {what} {when}', { what, when }),
  lighterLegs: (what, when) => t('Lighter on legs: {what} {when}', { what, when }),
  easyCardio: (what, when) => t('Cardio stays easy: {what} {when}', { what, when }),
  noCardio: (what, when) => t('No cardio block: {what} {when}', { what, when }),
};

/** What the plans of the next days changed about the workout; null when nothing. */
export function aheadText({ ahead, today }: SmartProposal, names: PlanNames): string | null {
  const { change } = ahead;
  if (change === null) return null;
  const { planned, done } = change;
  const what = planned
    ? plannedTitle(planned, names)
    : done
      ? asStart(doneName(done, names.catalogue) ?? '')
      : '';
  return AHEAD[change.kind](what, planned ? whenText(planned.day, today) : t('today'));
}

/** What the suggestion goes by. */
export const basisText = ({ advice }: SmartProposal): string =>
  t('Based on {sources}.', {
    sources: andList(
      [
        advice.done_today.length > 0 && t('what you trained today'),
        t('your recovery'),
        advice.from_week_plan && t('your week plan'),
      ].filter((source) => source !== false),
    ),
  });
