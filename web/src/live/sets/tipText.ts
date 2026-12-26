import type { LiveExercise, LiveSet, LiveWorkout } from '../../api/types';
import { readPercent, shareText } from '../../editor/percent';
import { formatClock } from '../../lib/format';
import { formatWeightOf, type WeightUnit } from '../../prefs/appPrefs';
import { effortText, showEffort, type EffortShown } from '../../prefs/effort';
import type { SetUnits } from './setText';
import { countOfReps } from '../../text/counts';
import { asStart, t } from '../../text/text';

/** What the suggestions of a workout say, in the app's words (`tip_text.dart`, `rule_text.dart`). */

export type SetTip = NonNullable<LiveSet['tip']>;
type Step = NonNullable<LiveExercise['progression']>;
type EasyWeek = NonNullable<LiveExercise['easy_week']>;
type Readiness = NonNullable<LiveWorkout['readiness']>;

/** A weight with its unit, to two decimals: `82.5 kg`. */
const weightText = (kilograms: number, unit: WeightUnit): string =>
  formatWeightOf(kilograms, unit, 2);

function rangeText({ reps_min: min, reps_max: max, or_more: orMore }: SetTip): string | null {
  if (min === null || max === null) return null;
  if (orMore) return `${min}+`;
  return min === max ? String(max) : `${min}-${max}`;
}

/** An effort to aim for, or in an easy week one not to pass: `RIR 1`, `RIR 3+`, `RPE ≤7`. */
function aimText(rir: number, scale: NonNullable<EffortShown>, isLimit: boolean): string {
  if (!isLimit) return effortText(rir, scale);
  const shown = showEffort(rir, scale);
  return scale === 'rir' ? t('RIR {rir}+', { rir: shown }) : t('RPE ≤{rpe}', { rpe: shown });
}

/**
 * What to do in a set: `82.5 kg × 6-8`, `60 kg × 5+`, `12 reps`, `35 s`, `60 kg · RIR 0`. Empty for
 * the next value of a list, which its reason names.
 */
export function tipTarget(
  tip: SetTip,
  { weight: unit, effort }: Pick<SetUnits, 'weight' | 'effort'>,
  isEasyWeek: boolean,
): string {
  const { weight, seconds, rir } = tip;
  if (seconds !== null) return t('{seconds} s', { seconds });
  const reps = rangeText(tip);
  if (weight === null && tip.reps_min !== null && tip.reps_min === tip.reps_max)
    return countOfReps(tip.reps_min);
  const work = [weight === null ? null : weightText(weight, unit), reps];
  return [
    work.filter((part) => part !== null).join(' × '),
    rir !== null && effort !== null ? aimText(rir, effort, isEasyWeek) : null,
  ]
    .filter(Boolean)
    .join(' · ');
}

const gain = (to: number | null, from: number | null): number => Math.abs((to ?? 0) - (from ?? 0));

/** Why a progression rule asks for what it does: `+2.5 kg: all sets hit 8`. */
export function stepReason(step: Step, unit: WeightUnit): string {
  const { misses } = step;
  const reached = step.reached ?? 0;
  const more = weightText(gain(step.weight, step.base_weight), unit);
  switch (step.outcome) {
    case 'up':
      return t('+{more}: all sets hit {reached}', { more, reached });
    case 'doubleUp':
      return t(
        '{reps, plural, one{+{more}: last set {reps} rep} other{+{more}: last set {reps} reps}}',
        { more, reps: reached },
      );
    case 'climb':
      return t('same weight, one more rep');
    case 'hold':
      return t('missed reps, again ({misses} of {limit})', {
        misses,
        limit: step.miss_limit ?? 0,
      });
    case 'reset':
      return misses === 1
        ? t('reset −10 %: missed reps')
        : t(
            '{misses, plural, one{reset −10 %: {misses} miss in a row} other{reset −10 %: {misses} misses in a row}}',
            { misses },
          );
    case 'repsUp':
      return t('+1 rep: all sets hit {reached}', { reached });
    case 'repsHold':
      return t('again, every set to {reps}', { reps: step.reps ?? 0 });
    case 'timeUp':
      return t('+{seconds} s: held every set', { seconds: gain(step.seconds, step.base_seconds) });
    case 'timeHold':
      return t('a set came up short, again');
    case 'timeReset':
      return t('reset −10 %: {misses} short in a row', { misses });
  }
}

type Reason = SetTip['reason'];

/** The reasons that are the same words every time. */
const REASON: Partial<Record<Reason, string>> = {
  warmupAdjusted: t('follows your warm-up'),
  historyIncrease: t('top reps last time'),
  historyDecrease: t('under the range last time'),
  syncedToHeaviest: t('same on every set'),
  sessionIncrease: t('last set was light'),
  sessionTopHit: t('last set hit the top'),
  sessionCarry: t('same as your last set'),
  sessionDecrease: t('last set fell short'),
  warmupIncrease: t('strong warm-ups today'),
  warmupDecrease: t('lighter warm-ups today'),
  warmupBased: t("from today's warm-ups"),
  afterBreak: t('back from a break'),
  intro: t('intro week, no increase'),
  readinessHold: t('kept for Readiness'),
  readinessLighter: t('lighter today'),
};

/** `15 reps at Yellow last time: try Red`. */
const nextChoice = ({ base_reps: reps, base_weight_text: from, weight_text: value }: SetTip) =>
  t(
    '{reps, plural, one{{reps} rep at {from} last time: try {to}} other{{reps} reps at {from} last time: try {to}}}',
    { reps: reps ?? 0, from: from ?? '', to: value ?? '' },
  );

/** `75% of your 120 kg max`, `75% of your 160 kg Back Squat max` where it is another exercise's. */
function percentReason(
  { percent, one_rep_max: max }: SetTip,
  unit: WeightUnit,
  maxOf?: string | null,
) {
  const share = readPercent(percent);
  if (share === null || max === null) return '';
  // An estimate, to one decimal as everywhere a maximum is shown.
  const values = { percent: shareText(share), weight: formatWeightOf(max, unit) };
  return maxOf
    ? t('{percent}% of your {weight} {exercise} max', { ...values, exercise: maxOf })
    : t('{percent}% of your {weight} max', values);
}

/**
 * Why a suggestion says what it says, in a few words; `step` is that of the exercise's rule,
 * `maxOf` the other exercise its percentages count from.
 */
export function tipReason(
  tip: SetTip,
  step: Step | null,
  unit: WeightUnit,
  maxOf?: string | null,
): string {
  const percent = Math.round((tip.factor ?? 1) * 100);
  const reps = tip.base_reps ?? 0;
  switch (tip.reason) {
    case 'warmup':
      return t('{percent}% of working weight', { percent });
    case 'warmupHistory':
      return tip.weight === tip.base_weight
        ? t('your warm-up last time')
        : t('your warm-up, scaled to today');
    case 'aimHigher':
      return t('{reps, plural, one{more than {reps} rep} other{more than {reps} reps}}', { reps });
    case 'deload':
      return t('deload, {percent}% of usual', { percent });
    case 'derived':
      return percent === 100
        ? t('same as working set')
        : t('{percent}% of working set', { percent });
    case 'rule':
      return step ? stepReason(step, unit) : '';
    case 'harderChoice':
      return nextChoice(tip);
    case 'percent':
      return percentReason(tip, unit, maxOf);
    default:
      return REASON[tip.reason] ?? '';
  }
}

/** The effort a week must ask for to be named as its limit: a plan to failure says nothing. */
const LEAST_RIR: Record<EasyWeek, number> = { intro: 1, deload: 3 };

/** What an intro or a deload week means for an exercise, with its effort as a limit. */
export function easyWeekText(week: EasyWeek, rir: number | null, effort: EffortShown): string {
  const isDeload = week === 'deload';
  if (rir === null || effort === null || rir < LEAST_RIR[week])
    return isDeload
      ? t('Deload · go lighter today.')
      : t('Intro week · stay well short of failure.');
  if (effort === 'rir')
    return isDeload
      ? t('Deload · RIR {rir} or more. Go lighter today.', { rir })
      : t('Intro week · RIR {rir} or more. Stay well short of failure.', { rir });
  const rpe = showEffort(rir, effort);
  return isDeload
    ? t('Deload · RPE {rpe} at most. Go lighter today.', { rpe })
    : t('Intro week · RPE {rpe} at most. Stay well short of failure.', { rpe });
}

export const breakText = (days: number): string =>
  t(
    "{days, plural, one{{days} day since your last workout. Don't add weight yet.} other{{days} days since your last workout. Don't add weight yet.}}",
    { days },
  );

const EASED = {
  hold: t('same weights as last time today.'),
  lighter: t('lighter today: one set fewer, no added weight.'),
  cardio: t('easier cardio today: zone 2, about a quarter shorter.'),
};

type EaseChange = NonNullable<Readiness['cardio_change']>;

/** What easing changed in the cardio: the intervals it replaced, or how much shorter it is. */
function easedCardioText({ intervals, zone, ...main }: EaseChange): string {
  const after = formatClock(main.seconds_after);
  return intervals
    ? t(
        'easier cardio today: {rounds} × {interval} intervals replaced by {after} steady in zone {zone}.',
        { rounds: intervals.rounds, interval: formatClock(intervals.seconds), after, zone },
      )
    : t('easier cardio today: zone {zone}, {after} instead of {before}.', {
        zone,
        after,
        before: formatClock(main.seconds_before),
      });
}

/** How the workout was eased for the day's Readiness. */
export function readinessText(readiness: Readiness): string {
  const { level, score, cardio_only: isCardio, cardio_change: change } = readiness;
  const eased = level === 'lighter' && isCardio ? 'cardio' : level;
  const text = eased === 'cardio' && change ? easedCardioText(change) : EASED[eased];
  if (score === null) return asStart(text);
  return t('Readiness {score} · {advice}', { score, advice: text });
}
