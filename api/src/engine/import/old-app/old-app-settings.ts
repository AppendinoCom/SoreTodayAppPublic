import type { JsonObject, Json } from '../../backup/backup-format.js';
import { platesConfigOf } from '../../loads/gym-weights-of.js';
import { isEntry, type Entry } from '../../plan-file/legacy/read.js';

const WEIGHT_UNITS = { kg: 'kg', lbs: 'lb', lb: 'lb' };
const THEME_MODES = { system: 'system', light: 'light', dark: 'dark' };
const TIMER_STYLES = { normal: 'normal', mini: 'mini', automatic: 'automatic' };
const TIMER_BEEPS = { off: 'off', end: 'end', '5sec': 'last5', '10sec': 'last10' };

const oneOf = (choices: Record<string, string>, value: unknown): string | undefined =>
  typeof value === 'string' && Object.hasOwn(choices, value) ? choices[value] : undefined;

const flag = (value: unknown): boolean | undefined =>
  typeof value === 'boolean' ? value : undefined;

/** The old app kept the same weights, in kilograms, under other names. */
function platesOf(old: unknown): Json | undefined {
  if (!isEntry(old)) return undefined;
  const config = platesConfigOf({
    bar: old['barWeight'],
    dumbbell: old['dumbbellBarWeight'],
    otherBar: old['otherBarWeight'],
    plates: old['availablePlates'],
  });
  return config === null ? undefined : { ...config, plates: [...config.plates] };
}

/**
 * The settings an export carries, by the key this app keeps them under. Newer exports have them
 * under `settings`, older ones at the top. One it does not have, or has in a form not known here,
 * is left out, so the lifter's own stays (the app's `legacySettingsChanges`).
 */
export function settingsOf(json: Entry): JsonObject {
  const source = isEntry(json['settings']) ? json['settings'] : json;
  const settings: Record<string, Json | undefined> = {
    weightUnit: oneOf(WEIGHT_UNITS, source['weightUnit']),
    themeMode: oneOf(THEME_MODES, source['themeMode']),
    timerEnabled: flag(source['timerEnabled']),
    timerStyle: oneOf(TIMER_STYLES, source['timerStyle']),
    timerBeep: oneOf(TIMER_BEEPS, source['timerBeepMode']),
    allowExtraSets: flag(source['allowExtraSets']),
    showProgressTips: flag(source['showProgressTips']),
    showPlatesCalculator: flag(source['showPlatesCalculator']),
    showSchedule: flag(source['showSchedule']),
    plates: platesOf(source['platesConfig']),
  };
  return Object.fromEntries(
    Object.entries(settings).flatMap(([key, value]) => (value === undefined ? [] : [[key, value]])),
  );
}
