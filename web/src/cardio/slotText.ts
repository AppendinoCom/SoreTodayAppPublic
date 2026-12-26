import { formatClock, formatMeters } from '../lib/format';
import { t } from '../text/text';

/** What the text reads of a stored set; plans of programs may leave any of it out. */
interface CardioSet {
  seconds?: number | undefined;
  meters?: number | undefined;
  cardio?: { kind?: string; block?: number } | undefined;
}

function amountText({ seconds, meters }: CardioSet): string {
  if (meters && seconds)
    return t('{distance} in {time}', {
      distance: formatMeters(meters),
      time: formatClock(seconds),
    });
  if (meters) return formatMeters(meters);
  return seconds ? formatClock(seconds) : '';
}

const sum = (sets: readonly CardioSet[], field: 'seconds' | 'meters'): number =>
  sets.reduce((total, set) => total + (set[field] ?? 0), 0);

/** The rounds of each interval set: `10 × 0:20 / 0:40`. */
function roundsOf(sets: readonly CardioSet[]): string[] {
  const blocks = new Map<number, CardioSet[]>();
  for (const set of sets) {
    const block = set.cardio?.block;
    if (block !== undefined) blocks.set(block, [...(blocks.get(block) ?? []), set]);
  }
  return [...blocks.values()].map((parts) => {
    const work = parts.filter((part) => part.cardio?.kind === 'work');
    const rest = parts.find((part) => part.cardio?.kind === 'recovery');
    const each = [work[0], rest].flatMap((part) => (part ? [amountText(part)] : []));
    return `${work.length} × ${each.filter(Boolean).join(' / ')}`;
  });
}

/** The interval sets of a session: `10 × 0:20 / 0:40`; empty for one without any. */
export const roundsText = (sets: readonly CardioSet[]): string => roundsOf(sets).join(' · ');

/** Whether the sets are a session with parts, not plain sets by time or distance. */
export const isSession = (sets: readonly CardioSet[]): boolean =>
  sets.some((set) => set.cardio !== undefined);

/** A session at a glance, as long and as far as it is and its rounds: `18:20 · 10 × 0:20 / 0:40`. */
export function sessionText(sets: readonly CardioSet[]): string {
  const total = [sum(sets, 'meters'), sum(sets, 'seconds')] as const;
  return [total[1] ? formatClock(total[1]) : '', total[0] ? formatMeters(total[0]) : '']
    .concat(roundsOf(sets))
    .filter(Boolean)
    .join(' · ');
}
