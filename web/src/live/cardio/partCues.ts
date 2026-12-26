import type { CardioGuide } from '../../api/types';
import type { DueBeep } from '../rest/restSound';
import { COUNTDOWN_SECONDS, elapsed, inPart, isRunning, type PartClock } from './partClock';

/**
 * The beeps still to come of a session that runs on untouched, as the app cues its phases: three
 * ticks before the next part and a longer one as it begins; nothing where the session ends. A goal
 * by time sounds once as it is reached. After a part by distance nobody knows yet when it ends.
 */
export function beepsAhead(
  clock: PartClock,
  {
    parts,
    goal,
  }: Pick<CardioGuide, 'goal'> & {
    parts: readonly Pick<CardioGuide['parts'][number], 'seconds'>[];
  },
  now: number,
): DueBeep[] {
  if (!isRunning(clock)) return [];
  // The clock counts whole seconds; the sound falls right on them.
  const over = ((now - Date.parse(clock.startedAt ?? '')) / 1000) % 1;
  if (goal !== null) {
    const left = goal.kind === 'time' ? (goal.value ?? 0) - elapsed(clock, now) - over : -1;
    return left > 0 ? [{ beep: 'end', inSeconds: left }] : [];
  }
  const beeps: DueBeep[] = [];
  let ends = -inPart(clock, now) - over;
  for (const part of parts.slice(clock.index, -1)) {
    if (part.seconds === null) break;
    ends += part.seconds;
    for (let left = COUNTDOWN_SECONDS; left > 0; left -= 1)
      if (ends - left >= 0) beeps.push({ beep: 'lastTick', inSeconds: ends - left });
    if (ends >= 0) beeps.push({ beep: 'end', inSeconds: ends });
  }
  return beeps;
}
