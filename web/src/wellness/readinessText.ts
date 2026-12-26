import type { ReadinessDetails, WellnessDay } from '../api/types';
import { bandName, fixed, signed } from './words';
import { t } from '../text/text';

type Part = ReadinessDetails['parts'][number];
type Warning = ReadinessDetails['warnings'][number];

/** The parts of a score in rows: what it is, its share, what it was made of, its points. */
export interface PartRow {
  key: string;
  name: string;
  /** "36%": its share of the score. */
  weight: string;
  value: string;
  points: number;
  /** What it adds to the score. */
  adds: number;
}

const NAMES: Record<string, string> = {
  hrv: t('Heart rate variability'),
  nightHr: t('Night heart rate'),
  sleep: t('Sleep'),
  body: t('Body'),
};

const whole = (value: number | null | undefined) => String(Math.round(value ?? 0));

function valueOf(part: Part, day: WellnessDay): string {
  const isTyped = part.from === 'typed';
  switch (part.part) {
    case 'hrv': {
      const values = {
        value: whole(part.value),
        kind: (part.kind ?? '').toUpperCase(),
        low: whole(part.low),
        high: whole(part.high),
      };
      return isTyped
        ? t('{value} ms typed · normal {low}–{high} ms', values)
        : t('{value} ms {kind} · normal {low}–{high} ms', values);
    }
    case 'nightHr': {
      const values = {
        value: whole(part.value),
        low: whole(part.low),
        high: whole(part.high),
      };
      return isTyped
        ? t('{value} bpm · normal {low}–{high} bpm · typed', values)
        : t('{value} bpm · normal {low}–{high} bpm', values);
    }
    case 'sleep':
      return [
        t('Sleep score {score}', { score: whole(part.value) }),
        bandName(day.scores?.sleepDetails?.band ?? ''),
      ]
        .filter(Boolean)
        .join(' · ');
    case 'body': {
      const answers = day.check_in;
      return answers === null
        ? ''
        : t('Check-in: rested {rested}, soreness {soreness}, stress {stress}', {
            rested: answers.rested,
            soreness: answers.soreness,
            stress: answers.stress,
          });
    }
    default:
      return '';
  }
}

export const readinessParts = (details: ReadinessDetails, day: WellnessDay): PartRow[] =>
  details.parts.map((part) => ({
    key: part.part,
    name: NAMES[part.part] ?? part.part,
    weight: `${Math.round(part.weight)}%`,
    value: valueOf(part, day),
    points: part.points,
    adds: (part.points * part.weight) / 100,
  }));

/** The sum under the parts: "62.4 – 8", "71.2, no warnings". */
export function readinessSum(details: ReadinessDetails): string {
  const { weighted, warningPoints } = details;
  return warningPoints > 0
    ? `${fixed(weighted)} – ${fixed(warningPoints)}`
    : t('{sum}, no warnings', { sum: fixed(weighted) });
}

export const loadPenaltyLine = (details: ReadinessDetails): string | null =>
  details.loadPenalty
    ? t("{points} off for yesterday's Strain {strain}, counted because there is no heart data.", {
        points: fixed(details.loadPenalty),
        strain: whole(details.yesterdayStrain),
      })
    : null;

export interface WarningRow {
  key: string;
  title: string;
  normal: string;
  /** Points taken off; 0 for a signal in its normal range. */
  points: number;
}

function warningTitle({ signal, value, fromMean }: Warning): string {
  if (signal === 'breathing') return t('Breathing {rate} /min', { rate: fixed(value) });
  if (signal === 'temperature')
    return t('Temperature {difference} °C above your mean', { difference: signed(fromMean) });
  return signal === 'spo2'
    ? t('SpO₂ {value} %', { value: fixed(value) })
    : `${signal} ${fixed(value)}`;
}

export const warningRows = (details: ReadinessDetails): WarningRow[] =>
  details.warnings.map((warning) => ({
    key: warning.signal,
    title: warningTitle(warning),
    normal: t('normal {low}–{high}', {
      low: fixed(warning.low ?? 0),
      high: fixed(warning.high ?? 0),
    }),
    points: warning.points,
  }));

const SOURCES: Record<string, string> = {
  watch: t('From your watch'),
  checkIn: t('From your check-in'),
  both: t('From your watch and your check-in'),
};

/** What it was worked out from, and whether the normal is still being learned. */
export const readinessSource = (details: ReadinessDetails): string =>
  [SOURCES[details.source], details.learning && t('Learning your normal')]
    .filter(Boolean)
    .join(' · ');
