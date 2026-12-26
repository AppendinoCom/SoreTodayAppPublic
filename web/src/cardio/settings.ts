import type { ActivityId, CardioCatalogue, CardioSettings, CardioSettingsChange } from './types';
import { t } from '../text/text';

/** The cardio settings as the settings page shows and changes them. */

export const FOCUS_LABEL: Record<CardioSettings['focus'], string> = {
  keepFit: t('Keep me fit'),
  beginner: t('Start running'),
  fiveK: '5 km',
  tenK: '10 km',
};

export const GOAL_LABEL: Record<CardioSettings['goal'], string> = {
  buildMuscle: t('Build muscle'),
  getStronger: t('Get stronger'),
  loseFat: t('Lose fat'),
  generalFitness: t('General fitness'),
};

type Range = CardioCatalogue['settings']['weekly'];

/** The lengths a choice offers, with the one that is set even when it lies between two of them. */
export function minuteOptions(range: Range, set: number): { value: string; label: string }[] {
  const steps = Math.floor((range.max - range.min) / range.step);
  const offered = Array.from({ length: steps + 1 }, (_, i) => range.min + i * range.step);
  const all = offered.includes(set) ? offered : [...offered, set].sort((a, b) => a - b);
  return all.map((minutes) => ({
    value: String(minutes),
    label: minutes === 0 ? t('None') : t('{minutes} min', { minutes }),
  }));
}

/** The activities not done, once `id` is switched. */
export const skippedWith = (
  skipped: readonly ActivityId[],
  id: ActivityId,
  does: boolean,
): ActivityId[] => (does ? skipped.filter((other) => other !== id) : [...skipped, id]);

/** The settings as a change makes them, shown until the API answers. */
export function settingsWith(
  settings: CardioSettings,
  change: CardioSettingsChange,
): CardioSettings {
  const { after_lifting: after, standalone, ...rest } = change;
  return {
    ...settings,
    ...(rest as Partial<CardioSettings>),
    after_lifting: { ...settings.after_lifting, ...after } as CardioSettings['after_lifting'],
    standalone: { ...settings.standalone, ...standalone } as CardioSettings['standalone'],
  };
}

export type ZoneTexts = readonly [string, string, string, string];
export const NO_ZONES: ZoneTexts = ['', '', '', ''];

export const zoneTexts = (bounds: CardioSettings['heart_zones']): ZoneTexts =>
  bounds === null ? NO_ZONES : (bounds.map(String) as unknown as ZoneTexts);

export type ZonesTyped =
  { state: 'unfinished' } | { state: 'wrong'; message: string } | { state: 'ok'; bounds: number[] };

/** What the typed lowest beats of zones 2 to 5 are: whole numbers that rise from zone to zone. */
export function zonesTyped(texts: ZoneTexts): ZonesTyped {
  if (texts.some((text) => text.trim() === '')) return { state: 'unfinished' };
  const bounds = texts.map((text) => Number(text.trim()));
  if (bounds.some((bpm) => !Number.isInteger(bpm) || bpm < 30 || bpm > 250))
    return { state: 'wrong', message: t('Use whole numbers between 30 and 250 bpm.') };
  const at = bounds.findIndex((bpm, i) => i > 0 && bpm <= bounds[i - 1]!);
  if (at > 0)
    return {
      state: 'wrong',
      message: t('Zone {zone} has to start above zone {lower}.', { zone: at + 2, lower: at + 1 }),
    };
  return { state: 'ok', bounds };
}
