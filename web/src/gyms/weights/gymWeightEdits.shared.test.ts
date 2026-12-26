import { describe, expect, it } from 'vitest';
import shared from '../../../../fixtures/gym-weight-edits.json';
import type { GymWeights } from '../../api/types';
import {
  addedBand,
  bandForm,
  bandLabels,
  bandOf,
  movedBand,
  removedBand,
  replacedBand,
  sortedByStrength,
  withBands,
  type GymBand,
} from './gymBands';
import { changedStack, toggledPlate, withPlates } from './loadedWeights';
import {
  openingMode,
  toggledWeight,
  weightChoices,
  withKettlebellCount,
  withPart,
  withTypedWeight,
  withUsualList,
  type ListKind,
} from './weightLists';
import { changedSeries, detectSeries, weightsOf } from './weightSeries';

type Weights = GymWeights | null;
type Edit = Record<string, unknown> & { do: string };
const { usual } = shared;

function editBands(weights: Weights, edit: Edit): Weights {
  const bands: GymBand[] = weights?.bands ?? [];
  const { index, from, to } = edit as unknown as { index: number; from: number; to: number };
  const next: Record<string, () => GymBand[]> = {
    addBand: () => addedBand(bands),
    moveBand: () => movedBand(bands, from, to),
    removeBand: () => removedBand(bands, index),
    sortBands: () => sortedByStrength(bands),
    band: () => {
      const form = { ...bandForm(bands[index]!, 'kg'), ...edit };
      return replacedBand(bands, index, bandOf(form, 'kg', bands[index]!));
    },
  };
  return withBands(weights, next[edit.do]!());
}

/** The edit of a case, done as the page does it. */
function edited(weights: Weights, edit: Edit): Weights {
  const { kind, kg, count } = edit as unknown as { kind: ListKind; kg: number; count: number };
  switch (edit.do) {
    case 'toggle':
      return toggledWeight(weights, kind, usual, kg);
    case 'type':
      return withTypedWeight(weights, kind, usual, kg);
    case 'count':
      return withKettlebellCount(weights, usual, kg, count);
    case 'usual':
      return withUsualList(weights, kind);
    case 'plate': {
      const plates = weights!.plates as Parameters<typeof toggledPlate>[0];
      return withPlates(weights, toggledPlate(plates, kg));
    }
    case 'stack': {
      const { min, max, step } = { ...weights!.stack!, ...edit };
      const stack = changedStack(weights!.stack!, { min, max, step });
      return stack === null ? weights : withPart(weights, 'stack', stack);
    }
    default:
      return editBands(weights, edit);
  }
}

/** The app does the same edits (`app/test/domain/gym/gym_weight_edits_shared_test.dart`). */
describe('the weights of a gym', () => {
  it('are picked from the same choices', () => {
    expect(weightChoices('dumbbells', 'kg')).toEqual(shared.choices.dumbbells.kg);
    expect(weightChoices('kettlebells', 'kg')).toEqual(shared.choices.kettlebells.kg);
  });

  it.each(shared.series)('$name', ({ weights, series }) => {
    const found = detectSeries(weights);
    if (series === null) return expect(found).toBeNull();
    const { lightest, heaviest, step, extras } = found!;
    expect({ lightest, heaviest, extras }).toEqual({
      lightest: series.lightest,
      heaviest: series.heaviest,
      extras: series.extras,
    });
    expect(step).toBeCloseTo(series.step, 6);
    expect(weightsOf(found!)).toEqual([...weights].sort((a, b) => a - b));
  });

  it.each(shared.changes)('$name', ({ weights, change, after }) => {
    expect(weightsOf(changedSeries(detectSeries(weights)!, change))).toEqual(after);
  });

  it.each(shared.opening)('open $kind as $mode', ({ kind, weights, mode }) => {
    expect(openingMode(kind as ListKind, weights)).toBe(mode);
  });

  it.each(shared.edits)('$name', ({ weights, edit, after }) => {
    expect(edited(weights as Weights, edit as Edit)).toEqual(after);
  });

  it.each(shared.labels)('name every band once', ({ bands, labels }) => {
    expect(bandLabels(bands)).toEqual(labels);
  });
});
