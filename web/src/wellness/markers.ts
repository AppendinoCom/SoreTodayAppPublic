import type { MarkerDetails, WellnessDay } from '../api/types';
import { formatNumber } from '../lib/format';
import { durationText, fixed, signed } from './words';
import { t } from '../text/text';

/** The biomarkers in the app's order and words (biomarker_text.dart); body weight has its page. */
export const MARKERS = [
  'hrv',
  'nightHr',
  'breathing',
  'spo2',
  'temperature',
  'timeAsleep',
  'vo2max',
  'steps',
  'activeEnergy',
] as const;

export type Marker = (typeof MARKERS)[number];

export const isMarker = (name: string): name is Marker =>
  (MARKERS as readonly string[]).includes(name);

export type MarkerValue = Pick<MarkerDetails, 'value'> & Partial<MarkerDetails>;

const NAMES: Record<Marker, string> = {
  hrv: t('HRV'),
  nightHr: t('Night heart rate'),
  breathing: t('Breathing'),
  spo2: t('SpO₂'),
  temperature: t('Temperature'),
  timeAsleep: t('Time asleep'),
  vo2max: t('VO₂ max'),
  steps: t('Steps'),
  activeEnergy: t('Active energy'),
};

const isTyped = (value: MarkerValue | undefined) => value?.from === 'typed';

/** A typed heart rate is a resting one. */
export const markerName = (marker: Marker, value?: MarkerValue): string =>
  marker === 'nightHr' && isTyped(value) ? t('Resting heart rate') : NAMES[marker];

export function markerTitle(marker: Marker, latest?: MarkerValue): string {
  if (marker === 'hrv') return t('Heart rate variability');
  if (marker === 'breathing') return t('Breathing rate');
  return markerName(marker, latest);
}

/** How HRV was measured, or that a value was typed or a night logged. */
export function markerKind(value: MarkerValue): string | null {
  if (value.from === 'typed') return t('typed');
  if (value.from === 'logged') return t('logged');
  return value.kind === 'sdnn' || value.kind === 'rmssd' ? value.kind.toUpperCase() : null;
}

/** What the values are, under the title of a marker's page. */
export function markerSubtitle(marker: Marker, latest?: MarkerValue): string {
  if (isTyped(latest)) return t('Typed into your morning check-in');
  if (marker === 'hrv')
    return latest?.kind === 'rmssd' ? t('RMSSD, during sleep') : t('SDNN, during sleep');
  if (marker === 'nightHr' && latest?.kind === 'store')
    return t('Resting heart rate from the health store');
  if (marker === 'temperature' && latest?.kind === 'deviation')
    return t("During sleep, against the device's own baseline");
  if (marker === 'timeAsleep') return t('The main sleep of each night');
  return marker === 'vo2max' || marker === 'steps' || marker === 'activeEnergy'
    ? t('From the health store')
    : t('During sleep');
}

export const MARKER_ABOUT: Record<Marker, string> = {
  hrv: t(
    'HRV moves from night to night with sleep, training, travel and stress; the trend tells more than one night. Apple Health records SDNN and Android records RMSSD, so compare it only with your own.',
  ),
  nightHr: t(
    'Your average heart rate while asleep, or the resting heart rate when the night has none. A few beats over your normal often follows a hard day, a late meal or a short night.',
  ),
  breathing: t(
    'Breaths a minute while asleep, a number that stays steady for most people. A night well over your normal stands out more than the number itself.',
  ),
  spo2: t(
    'How much oxygen your blood carries while asleep, as your watch measures it. It moves little from night to night, so compare it with your own normal.',
  ),
  temperature: t(
    'Your temperature while asleep, as the watch measures it. Small changes against your own normal tell more than the number itself.',
  ),
  timeAsleep: t(
    'The time asleep in the main sleep of each night, from your watch or the night you logged. It is marked only under 90 % of the sleep you needed that night.',
  ),
  vo2max: t(
    'An estimate of your aerobic fitness, made by your watch from walks, runs and heart rate. It moves slowly, over weeks of cardio.',
  ),
  steps: t(
    'The steps of each day, as the health store counts them. Days vary a lot, so the average says more than one day.',
  ),
  activeEnergy: t(
    'The energy burned by moving, rest left out, as the health store counts it. Days vary a lot, so the average says more than one day.',
  ),
};

const UNITS: Record<Marker, string> = {
  hrv: t('ms'),
  nightHr: t('bpm'),
  breathing: t('/min'),
  spo2: '%',
  temperature: '°C',
  timeAsleep: '',
  vo2max: t('ml/kg/min'),
  steps: '',
  activeEnergy: t('kcal'),
};

export const markerUnit = (marker: Marker): string => UNITS[marker];

/** A deviation from the device's own baseline; one that rounds to nothing has no sign. */
const deviation = (value: number): string =>
  fixed(Math.abs(value)) === fixed(0) ? fixed(0) : signed(value);

/** A value alone, for a range or an axis. */
export function markerNumber(marker: Marker, value: number, kind?: string | null): string {
  switch (marker) {
    case 'timeAsleep':
      return durationText(value);
    case 'temperature':
      return kind === 'deviation' ? deviation(value) : fixed(value);
    case 'breathing':
    case 'vo2max':
      return fixed(value);
    default:
      return formatNumber(value, 0);
  }
}

/** With its unit: "51 ms", "7 h 12 min". */
export function markerAmount(marker: Marker, value: number, kind?: string | null): string {
  const unit = UNITS[marker];
  const number = markerNumber(marker, value, kind);
  return unit === '' ? number : `${number} ${unit}`;
}

/** "42–60"; "±0.2" for a deviation around zero. */
export function markerRange(marker: Marker, value: MarkerValue): string | null {
  const { low, high, kind } = value;
  if (low == null || high == null) return null;
  const [from, to] = [markerNumber(marker, low, kind), markerNumber(marker, high, kind)];
  if (marker !== 'temperature' || kind !== 'deviation') return `${from}–${to}`;
  const [below, above] = [from, to].map((text) => text.replace(/^[+−]/, ''));
  return below === above && from !== to ? `±${above}` : `${from} – ${to}`;
}

/** The 7-day average, then the normal range, the sleep needed or how far the normal has come. */
export function markerCaption(marker: Marker, value: MarkerValue): string {
  const range = markerRange(marker, value);
  const normal =
    value.needed != null
      ? t('needed {duration}', { duration: durationText(value.needed) })
      : range !== null
        ? t('normal {range}', { range })
        : value.nights != null
          ? t('No normal yet · {nights} of 7 days', { nights: value.nights })
          : null;
  const average =
    value.average == null
      ? null
      : t('7-day {average}', { average: markerNumber(marker, value.average, value.kind) });
  return [average, normal].filter(Boolean).join(' · ');
}

/** Where a value stands, as the app says it under its strip. */
export function markerStanding(marker: Marker, value: MarkerValue): string | null {
  const { low, high } = value;
  if (low == null || high == null) return null;
  if (marker === 'timeAsleep')
    return value.value < low ? t('Short of sleep needed') : t('Enough sleep');
  if (value.value < low) return t('Below your normal');
  return value.value > high ? t('Above your normal') : t('In your normal range');
}

/** The plain signals of a day, as the health store gave them. */
function measured(day: WellnessDay): Partial<Record<Marker, MarkerValue>> {
  const { values } = day;
  const sleep = values.sleep;
  const found: Partial<Record<Marker, MarkerValue | null>> = {
    hrv: valueOf(values.hrv, values.hrvKind),
    nightHr: valueOf(values.nightHr, values.restingKind),
    breathing: valueOf(values.respiratoryRate),
    spo2: valueOf(values.spo2),
    temperature: valueOf(values.temperature, values.temperatureKind),
    timeAsleep: valueOf(sleep?.start && sleep.end ? sleep.asleepMinutes : null),
    vo2max: valueOf(values.vo2max),
    steps: valueOf(values.steps),
    activeEnergy: valueOf(values.activeEnergy),
  };
  return Object.fromEntries(Object.entries(found).filter(([, value]) => value !== null));
}

const valueOf = (value: number | null | undefined, kind?: string | null): MarkerValue | null =>
  value == null ? null : { value, ...(kind == null ? {} : { kind }) };

/**
 * The biomarkers of a day as the phone worked them out: the latest values up to it with their
 * averages and normal ranges. A day from an older app has none of that, so it shows what was
 * measured alone.
 */
export function markersOf(day: WellnessDay): Partial<Record<Marker, MarkerValue>> {
  return day.scores?.markers ?? measured(day);
}
