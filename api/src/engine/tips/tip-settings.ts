import {
  WEIGHT_STEPS,
  WEIGHT_UNITS,
  type SuggestedWeightStep,
  type WeightUnit,
} from '../loads/lifter-unit.js';
import { platesConfigOf } from '../loads/gym-weights-of.js';
import { DEFAULT_PLATES, type PlatesConfig } from '../loads/plate-loading.js';

/** What the lifter's settings say about suggestions. */
export interface TipSettings {
  unit: WeightUnit;
  step: SuggestedWeightStep;
  plates: PlatesConfig;
  /** Whether suggestions are shown at all. */
  showsTips: boolean;
  /** The plates calculator is on: a suggestion is then a weight the plates can make. */
  showsPlates: boolean;
  /** Effort is tracked where the program or the routine does not say. */
  tracksEffort: boolean;
}

/** The settings the suggestions read, by the names the app stores them under. */
export const TIP_SETTINGS = [
  'weightUnit',
  'suggestedWeightStep',
  'plates',
  'showProgressTips',
  'showPlatesCalculator',
  'trackEffort',
] as const;

const isOn = (value: unknown): boolean => (typeof value === 'boolean' ? value : true);

/** The settings as stored; anything missing or unknown keeps the app's default. */
export function tipSettingsOf(stored: ReadonlyMap<string, unknown>): TipSettings {
  const read = (key: (typeof TIP_SETTINGS)[number]) => stored.get(key);
  return {
    unit: WEIGHT_UNITS.find((unit) => unit === read('weightUnit')) ?? 'kg',
    step: WEIGHT_STEPS.find((step) => step === read('suggestedWeightStep')) ?? 'usual',
    plates: platesConfigOf(read('plates')) ?? DEFAULT_PLATES,
    showsTips: isOn(read('showProgressTips')),
    showsPlates: isOn(read('showPlatesCalculator')),
    tracksEffort: isOn(read('trackEffort')),
  };
}
