import type { CardioGuide } from '../../api/types';
import { distanceText, paceText } from '../../cardio/details';
import { PART_LABEL, zoneTarget } from '../../cardio/labels';
import type { CardioActivity } from '../../cardio/types';
import { formatClock, formatNumber } from '../../lib/format';
import type { DistanceUnit } from '../../prefs/appPrefs';
import type { GuidePart } from './partClock';
import { t, tc } from '../../text/text';

/** The words of a session being led, the app's own (app/lib/l10n/app_en.arb). */

/** `Round 2 of 5` in an interval set, else `Block 1 of 3`; nothing for a session of one part. */
export function placeText({ round, block }: Pick<GuidePart, 'round' | 'block'>): string {
  if (round) return t('Round {round} of {rounds}', { round: round.at, rounds: round.of });
  return block.of > 1 ? t('Block {block} of {blocks}', { block: block.at, blocks: block.of }) : '';
}

export function partLabel(kind: GuidePart['kind'], isRunWalk: boolean): string {
  if (isRunWalk && kind === 'work') return tc('interval', 'Run');
  if (isRunWalk && kind === 'recovery') return tc('interval', 'Walk');
  return PART_LABEL[kind];
}

/** How long a part is: `1:00`, `400 m`. */
export function amountText(
  { seconds, meters }: Pick<GuidePart, 'seconds' | 'meters'>,
  unit: DistanceUnit,
): string {
  if (meters !== null)
    return meters < 1000 && unit === 'km' ? `${Math.round(meters)} m` : distanceText(meters, unit);
  return seconds === null ? '' : formatClock(seconds);
}

/** `4:40–5:00 /km`, `11.8–12.4 km/h`: the ends that read the same are said once. */
function paceRange(
  [from, to]: readonly number[],
  style: CardioActivity['pace_style'],
  unit: DistanceUnit,
): string | null {
  const ends = [from, to].map((pace) => (pace ? paceText(pace, style, unit) : null));
  const [fast, slow] = ends;
  if (!fast || !slow) return null;
  if (fast === slow) return fast;
  // A speed rises where a pace falls: the smaller number comes first either way.
  const [first, last] = style === 'speed' ? [slow, fast] : [fast, slow];
  return `${first.split(' ')[0]}–${last}`;
}

/** What to keep to in a part: `Zone 4 · 155–167 bpm · Effort 8/10 · 4:40–5:00 /km`. */
export function targetText(
  part: Pick<GuidePart, 'effort' | 'zone_from' | 'zone_to' | 'pace' | 'incline'>,
  of: { bounds: readonly number[] | null; style: CardioActivity['pace_style']; unit: DistanceUnit },
): string {
  const { effort, zone_from: from, zone_to: to, pace, incline } = part;
  return [
    zoneTarget(from, to, of.bounds),
    t('Effort {effort}/10', { effort }),
    pace && paceRange(pace, of.style, of.unit),
    incline !== null && t('{percent} % incline', { percent: formatNumber(incline, 1) }),
  ]
    .filter(Boolean)
    .join(' · ');
}

/** `Next: 1:30 Rest`, `Last segment`. */
export function nextText(
  { parts, run_walk: isRunWalk }: CardioGuide,
  index: number,
  unit: DistanceUnit,
): string {
  const next = parts[index + 1];
  if (!next) return parts.length > 1 ? t('Last segment') : '';
  return t('Next: {amount} {part}', {
    amount: amountText(next, unit),
    part: partLabel(next.kind, isRunWalk),
  });
}

/** `Goal 30:00`, `Goal 5 km`; nothing for a session without one. */
export function goalText(goal: CardioGuide['goal'], unit: DistanceUnit): string {
  if (goal === null || goal.value === null) return '';
  const { kind, value } = goal;
  return t('Goal {goal}', {
    goal: kind === 'time' ? formatClock(value) : distanceText(value, unit),
  });
}
