import type { ExerciseSession, RecordKind } from '../../../api/types';
import { formatClock, formatNumber } from '../../../lib/format';
import { shownWeight } from '../../../stats/metrics';
import { distanceText, hoursText, paceText, type Units } from '../../../stats/words';
import { t } from '../../../text/text';
import { countOfReps } from '../../../text/counts';

/** What the chart of an exercise can follow, session by session. */
export interface Measure {
  key: string;
  label: string;
  /** The record that marks a session as a best; null for one that has none. */
  record: RecordKind | null;
  /** In the unit of the axis; null for a session without it. */
  value: (session: ExerciseSession, units: Units) => number | null;
  format: (value: number, units: Units) => string;
  axisUnit: (units: Units) => string | undefined;
  /** The axis counts minutes and seconds. */
  isClock?: boolean;
  isCount?: boolean;
}

const METERS_PER = { km: 1000, mi: 1609.344 } as const;
const weight = (kilograms: number | null, units: Units) =>
  kilograms === null ? null : shownWeight(kilograms, units.weight);
const weightText = (value: number, units: Units) => `${formatNumber(value)} ${units.weight}`;

const LIFTING: readonly Measure[] = [
  {
    key: 'max',
    label: t('Est. 1RM'),
    record: 'oneRepMax',
    value: (session, units) => weight(session.best_one_rep_max, units),
    format: weightText,
    axisUnit: (units) => units.weight,
  },
  {
    key: 'top',
    label: t('Heaviest set'),
    record: 'weight',
    value: (session, units) => weight(session.top_weight, units),
    format: weightText,
    axisUnit: (units) => units.weight,
  },
  {
    key: 'volume',
    label: t('Volume'),
    record: 'volume',
    value: (session, units) => (session.volume > 0 ? weight(session.volume, units) : null),
    format: (value, units) => `${formatNumber(value, 0)} ${units.weight}`,
    axisUnit: (units) => units.weight,
  },
  {
    key: 'most',
    label: t('Most reps'),
    record: 'reps',
    value: (session) => session.most_reps,
    format: (value) => countOfReps(value),
    axisUnit: () => undefined,
    isCount: true,
  },
  {
    key: 'reps',
    label: t('All reps'),
    record: null,
    value: (session) => (session.total_reps > 0 ? session.total_reps : null),
    format: (value) => countOfReps(value),
    axisUnit: () => undefined,
    isCount: true,
  },
  {
    key: 'time',
    label: t('Time'),
    record: 'duration',
    value: (session) => session.seconds,
    format: (value) => formatClock(value),
    axisUnit: () => undefined,
    isClock: true,
  },
];

const CARDIO: readonly Measure[] = [
  {
    key: 'distance',
    label: t('Distance'),
    record: 'distance',
    value: (session, units) =>
      session.meters === null ? null : session.meters / METERS_PER[units.distance],
    format: (value, units) => distanceText(value * METERS_PER[units.distance], units.distance),
    axisUnit: (units) => units.distance,
  },
  {
    key: 'minutes',
    label: t('Time'),
    record: 'duration',
    value: (session) => (session.seconds === null ? null : session.seconds / 60),
    format: (value) => hoursText(value * 60),
    axisUnit: () => 'min',
  },
  {
    key: 'pace',
    label: t('Pace'),
    record: 'pace',
    value: (session, units) =>
      session.pace === null ? null : (session.pace * METERS_PER[units.distance]) / 1000,
    format: (value, units) => paceText((value * 1000) / METERS_PER[units.distance], units.distance),
    axisUnit: (units) => `/${units.distance}`,
    isClock: true,
  },
];

/** The measures any of the sessions has a value of, the telling one first. */
export function measuresOf(
  sessions: readonly ExerciseSession[],
  isCardio: boolean,
  units: Units,
): Measure[] {
  return (isCardio ? CARDIO : LIFTING).filter((measure) =>
    sessions.some((session) => measure.value(session, units) !== null),
  );
}
