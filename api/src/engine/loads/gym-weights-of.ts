import { isRecord } from '../plan/program-day.js';
import { DEFAULT_PLATES, type PlatesConfig } from './plate-loading.js';

/**
 * What a gym says about its weights, read from its document as the app reads it
 * (`GymWeights.fromJson`): what makes no sense is left unsaid. Kilograms.
 */
export interface GymWeightsRead {
  dumbbells: number[] | null;
  kettlebells: number[] | null;
  /** The kettlebells the gym has two of; null when it cannot say. */
  kettlebellPairs: number[] | null;
  plates: PlatesConfig | null;
  /** Every weight of the machine stacks, lightest first. */
  stack: number[] | null;
}

const toGram = (kilograms: number): number => Math.round(kilograms * 1000) / 1000;

const amount = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) && value >= 0 ? value : null;

/** Each weight once, to the gram, lightest first. */
function listOf(value: unknown): number[] | null {
  if (!Array.isArray(value)) return null;
  const weights = value.map(amount).flatMap((kg) => (kg !== null && kg > 0 ? [toGram(kg)] : []));
  return [...new Set(weights)].sort((a, b) => a - b);
}

function pairsOf(kettlebells: number[] | null, counts: unknown): number[] | null {
  if (kettlebells === null || !Array.isArray(counts)) return null;
  const twice = new Set(
    counts
      .filter(isRecord)
      .flatMap(({ kg, count }) =>
        amount(kg) !== null && typeof count === 'number' && count > 1 ? [toGram(kg as number)] : [],
      ),
  );
  return kettlebells.filter((kg) => twice.has(kg));
}

/** Two plates a lifter could not tell apart (a gram) are one. */
function tidyPlates(value: unknown): number[] {
  const plates: number[] = [];
  for (const plate of Array.isArray(value) ? value.map(amount) : [])
    if (plate !== null && plate > 0 && !plates.some((known) => Math.abs(known - plate) < 0.001))
      plates.push(plate);
  return plates.sort((a, b) => b - a);
}

/** A stored config; a weight that is missing or makes no sense keeps its default. */
export function platesConfigOf(value: unknown): PlatesConfig | null {
  if (!isRecord(value)) return null;
  const plates = tidyPlates(value['plates']);
  return {
    bar: amount(value['bar']) ?? DEFAULT_PLATES.bar,
    dumbbell: amount(value['dumbbell']) ?? DEFAULT_PLATES.dumbbell,
    otherBar: amount(value['otherBar']) ?? DEFAULT_PLATES.otherBar,
    plates: plates.length > 0 ? plates : DEFAULT_PLATES.plates,
  };
}

/** The weights of a stack from `min` to `max` in steps. */
export const stackWeights = (min: number, max: number, step: number): number[] =>
  Array.from({ length: Math.floor((max - min) / step + 1e-6) + 1 }, (_, index) =>
    toGram(min + index * step),
  );

function stackOf(value: unknown): number[] | null {
  if (!isRecord(value)) return null;
  const [min, max, step] = [amount(value['min']), amount(value['max']), amount(value['step'])];
  if (min === null || max === null || step === null || step <= 0 || max <= min) return null;
  return stackWeights(min, max, step);
}

export function readGymWeights(weights: unknown): GymWeightsRead {
  const read = isRecord(weights) ? weights : {};
  const kettlebells = listOf(read['kettlebells']);
  return {
    dumbbells: listOf(read['dumbbells']),
    kettlebells,
    kettlebellPairs: pairsOf(kettlebells, read['kettlebellCounts']),
    plates: platesConfigOf(read['plates']),
    stack: stackOf(read['stack']),
  };
}
