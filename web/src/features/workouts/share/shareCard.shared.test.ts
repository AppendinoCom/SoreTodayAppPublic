import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import type { RecordKind } from '../../../api/types';
import type { BestSet, SharedSet } from './bestSet';
import { buildShareCard, type ShareFormat } from './shareCard';

interface Case {
  name: string;
  format: ShareFormat;
  hide_weights: boolean;
  hide_body_weight: boolean;
  exercises: { exercise: string; sets: SharedSet[] }[];
  records: Record<string, RecordKind[]>;
  distance_ids: string[];
  body_weight: number | null;
  card: {
    volume: number | null;
    meters: number | null;
    body_weight: number | null;
    records: number;
    more: number;
    rows: {
      exercise: string;
      sets: number;
      warmup: boolean;
      best: BestSet | null;
      records: RecordKind[];
    }[];
  };
}

const { cases } = JSON.parse(
  readFileSync(new URL('../../../../../fixtures/share-card.json', import.meta.url), 'utf8'),
) as { cases: Case[] };

describe('the image of a workout', () => {
  it.each(cases)('$name', (given) => {
    const card = buildShareCard(
      {
        exercises: given.exercises.map(({ exercise, sets }) => ({ exercise_id: exercise, sets })),
        records: new Map(Object.entries(given.records)),
        distanceIds: new Set(given.distance_ids),
        bodyWeight: given.body_weight,
      },
      {
        format: given.format,
        hideWeights: given.hide_weights,
        hideBodyWeight: given.hide_body_weight,
      },
    );
    const { rows, ...facts } = given.card;
    expect(card).toEqual({
      ...{ volume: facts.volume, meters: facts.meters, bodyWeight: facts.body_weight },
      ...{ recordCount: facts.records, more: facts.more },
      rows: rows.map(({ exercise, warmup, ...row }) => ({
        ...row,
        exerciseId: exercise,
        isWarmup: warmup,
      })),
    });
  });
});
