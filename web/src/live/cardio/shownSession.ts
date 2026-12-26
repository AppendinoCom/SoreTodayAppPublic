import type { DistanceUnit } from '../../prefs/appPrefs';
import type { CardioActivity } from '../../cardio/types';
import { formatClock } from '../../lib/format';
import { amountText, goalText, nextText, partLabel, placeText, targetText } from './guideText';
import {
  elapsed,
  inPart,
  isOver,
  isStarted,
  phaseOf,
  type GuidePart,
  type PartClock,
  type Phase,
} from './partClock';
import { deletedParts, type LiveSession } from './session';
import { t } from '../../text/text';

/** What a session says of itself at a glance. */
export interface ShownSession {
  /** The time in large: what is left of the part, else what was run. */
  counter: string;
  /** The part on, and what kind it is; empty where there is only one. */
  label: string;
  kind: GuidePart['kind'] | null;
  /** `Round 2 of 5 · 12:30 to go`. */
  place: string;
  /** What to keep to, then what comes next. */
  lines: string[];
}

export interface ShownBy {
  bounds: readonly number[] | null;
  style: CardioActivity['pace_style'];
  unit: DistanceUnit;
}

function openSession({ guide }: LiveSession, seconds: number, unit: DistanceUnit): ShownSession {
  const { goal } = guide;
  const text = goalText(goal, unit);
  const isReached = goal?.kind === 'time' && goal.value !== null && seconds >= goal.value;
  return {
    ...{ counter: formatClock(seconds), label: '', kind: null, place: '' },
    lines: text === '' ? [] : [isReached ? t('{goal} reached', { goal: text }) : text],
  };
}

function partShown(
  { guide }: LiveSession,
  clock: PartClock,
  phase: Phase,
  now: number,
  by: ShownBy,
): ShownSession {
  const part = guide.parts[clock.index]!;
  const isByHand = phase.left === null;
  return {
    counter: isByHand ? amountText(part, by.unit) : formatClock(phase.left ?? 0),
    ...{ label: partLabel(part.kind, guide.run_walk), kind: part.kind },
    place: [placeText(part), t('{clock} to go', { clock: formatClock(phase.toGo) })]
      .filter(Boolean)
      .join(' · '),
    lines: [
      targetText(part, by),
      nextText(guide, clock.index, by.unit),
      isByHand && isStarted(clock)
        ? t('{clock} in this segment', { clock: formatClock(inPart(clock, now)) })
        : '',
    ].filter(Boolean),
  };
}

export function shownSession(
  session: LiveSession,
  clock: PartClock,
  now: number,
  by: ShownBy,
): ShownSession {
  const seconds = elapsed(clock, now);
  if (isOver(clock)) {
    const isWhole = clock.done.length >= session.guide.parts.length;
    const done = clock.done.reduce((sum, each) => sum + each, 0);
    return {
      ...{
        counter: formatClock(done),
        label: isWhole ? t('All segments done') : t('Session ended'),
      },
      ...{ kind: null, place: '', lines: [] },
    };
  }
  const phase = session.guide.goal === null ? phaseOf(clock, session.guide.parts, now) : null;
  return phase === null
    ? openSession(session, seconds, by.unit)
    : partShown(session, clock, phase, now, by);
}

/** What the form of the result starts with: the time run, else what was planned. */
export function plannedResult(
  { guide, lines }: LiveSession,
  clock: PartClock,
  now: number,
): { seconds: number; meters: number | null } {
  const { goal } = guide;
  const deleted = deletedParts(lines, clock);
  const parts = guide.parts.filter((_, at) => !deleted.has(at));
  const without = clock.done.reduce((sum, each, at) => sum + (deleted.has(at) ? each : 0), 0);
  const planned = parts.reduce((sum, part) => sum + part.estimated_seconds, 0);
  const aimed = goal?.kind === 'time' ? (goal.value ?? 0) : planned;
  const isByDistance = parts.every((part) => part.meters !== null);
  const covered = parts.reduce((sum, part) => sum + (part.meters ?? 0), 0);
  return {
    seconds: isStarted(clock) ? elapsed(clock, now) - without : aimed,
    meters: goal?.kind === 'distance' ? goal.value : isByDistance ? covered : null,
  };
}
