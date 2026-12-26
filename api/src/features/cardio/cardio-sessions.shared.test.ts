import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import {
  canRunBlocks,
  segmentsOfBlocks,
  withBlockAdded,
  withBlockMoved,
  type CardioBlock,
} from '../../engine/cardio/block.js';
import { segmentSeconds, type CardioSegment } from '../../engine/cardio/segment.js';
import { afterLiftingSegments, plannedSegments } from '../../engine/cardio/session.js';
import { blocksOfSlot, setsOfSegments, type CardioSlotSets } from '../../engine/cardio/slot.js';
import {
  builtSessionType,
  newBlock,
  templateBlocks,
  templateOfSegments,
  type CardioTemplate,
  type NewBlock,
  type SessionType,
} from '../../engine/cardio/template.js';

interface Result {
  sets: CardioSlotSets;
  seconds: number;
}
interface SharedCases {
  templates: (Result & { template: CardioTemplate; minutes: number; type: SessionType })[];
  planned: (Result & { type: SessionType; modality: string; minutes: number })[];
  after_lifting: (Result & { minutes: number })[];
  stored: (Result & {
    name: string;
    slot: Record<string, unknown>;
    blocks: Record<string, unknown>[];
    template: CardioTemplate;
    can_run: boolean;
  })[];
  changes: (Result & {
    template: CardioTemplate;
    minutes: number;
    add?: NewBlock;
    move?: { from: number; to: number };
  })[];
}

// The app is the reference: app/lib/domain/cardio reads the same file in its tests.
const cases = JSON.parse(
  readFileSync(new URL('../../../../fixtures/cardio-sessions.json', import.meta.url), 'utf8'),
) as SharedCases;

const resultOf = (segments: readonly CardioSegment[]): Result => ({
  sets: setsOfSegments(segments),
  seconds: segments.reduce((sum, segment) => sum + segmentSeconds(segment), 0),
});
const ofBlocks = (blocks: readonly CardioBlock[]) => resultOf(segmentsOfBlocks(blocks));
const expected = ({ sets, seconds }: Result): Result => ({ sets, seconds });

const shapeOf = (block: CardioBlock) =>
  block.type === 'step'
    ? { step: block.part.cardio.kind }
    : { intervals: block.rounds, rest_after_last: block.restAfterLast };

describe('a cardio session (shared cases with the app)', () => {
  it.each(cases.templates)('fills in $template for $minutes minutes', (c) => {
    const blocks = templateBlocks(c.template, c.minutes);
    expect(ofBlocks(blocks)).toEqual(expected(c));
    expect(builtSessionType(c.template, blocks)).toBe(c.type);
  });

  it.each(cases.planned)('starts $type on $modality for $minutes minutes', (c) => {
    expect(resultOf(plannedSegments(c.type, c.modality, c.minutes))).toEqual(expected(c));
  });

  it.each(cases.after_lifting)('starts a block after lifting of $minutes minutes', (c) => {
    expect(resultOf(afterLiftingSegments(c.minutes))).toEqual(expected(c));
  });

  it.each(cases.stored)('reads $name as blocks and back', (c) => {
    const blocks = blocksOfSlot(c.slot);
    expect(blocks.map(shapeOf)).toEqual(c.blocks);
    expect(templateOfSegments(segmentsOfBlocks(blocks))).toBe(c.template);
    expect(canRunBlocks(blocks)).toBe(c.can_run);
    expect(ofBlocks(blocks)).toEqual(expected(c));
  });

  it.each(cases.changes)('changes $template: $add $move', (c) => {
    const blocks = templateBlocks(c.template, c.minutes);
    const changed =
      c.move === undefined
        ? withBlockAdded(blocks, newBlock(c.add as NewBlock))
        : withBlockMoved(blocks, c.move.from, c.move.to);
    expect(ofBlocks(changed)).toEqual(expected(c));
  });
});
