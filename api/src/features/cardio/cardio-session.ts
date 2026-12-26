import {
  blocksOfSegments,
  canRunBlocks,
  metersOfSegments,
  secondsOfBlock,
  segmentsOfBlocks,
  withBlockAdded,
  withBlockMoved,
  type CardioBlock,
} from '../../engine/cardio/block.js';
import type { ModalityId } from '../../engine/cardio/modality.js';
import { activityCardio, startMinutes, type PlannedActivity } from '../../engine/cardio/planned.js';
import {
  segmentSeconds,
  targetOf,
  zoneSpanOf,
  type CardioSegment,
} from '../../engine/cardio/segment.js';
import { plannedSegments } from '../../engine/cardio/session.js';
import { blocksOfSlot, plannedSegmentsOf, setsOfSegments } from '../../engine/cardio/slot.js';
import {
  builtSessionType,
  newBlock,
  templateBlocks,
  templateOfSegments,
  type CardioTemplate,
  type SessionType,
} from '../../engine/cardio/template.js';
import { ApiError } from '../../plugins/api-error.js';
import type { BlockInput, SessionRequest, SessionView } from './cardio.schemas.js';

/** A session worked out from what a client has of it: a template, blocks, a slot or a plan. */

interface Source {
  blocks: CardioBlock[];
  template: CardioTemplate;
  type?: SessionType;
  modality?: ModalityId;
}

type PartInput = Extract<BlockInput, { type: 'step' }>['part'];

const partOf = ({ seconds, meters, cardio }: PartInput): CardioSegment => ({
  ...(seconds === undefined ? {} : { seconds }),
  ...(meters === undefined ? {} : { meters }),
  cardio: targetOf(cardio),
});

function blockOf(input: BlockInput): CardioBlock {
  if (input.type === 'step') return { type: 'step', part: partOf(input.part) };
  return {
    type: 'intervals',
    work: partOf(input.work),
    rest: partOf(input.rest),
    rounds: input.rounds,
    restAfterLast: input.rest_after_last,
  };
}

function plannedSource(activity: PlannedActivity, minutes: number | null): Source {
  const cardio = activityCardio(activity, minutes);
  if (cardio === null)
    throw new ApiError(400, 'not_cardio', 'This activity does not start a cardio session');
  const segments = plannedSegments(cardio.type, cardio.modality, startMinutes(activity, minutes));
  return { blocks: blocksOfSegments(segments), template: 'custom', ...cardio };
}

function sourceOf(request: SessionRequest): Source {
  const { template, minutes, blocks, slot, activity } = request;
  if (blocks !== undefined) return { blocks: blocks.map(blockOf), template: template ?? 'custom' };
  if (slot !== undefined) {
    const read = blocksOfSlot(slot);
    return { blocks: read, template: template ?? templateOfSegments(segmentsOfBlocks(read)) };
  }
  if (activity !== undefined) return plannedSource(activity, minutes ?? null);
  if (template !== undefined) return { blocks: templateBlocks(template, minutes), template };
  throw new ApiError(
    400,
    'validation_failed',
    'Give a template, blocks, a slot or a planned activity',
  );
}

function changed(blocks: CardioBlock[], { add, move }: SessionRequest): CardioBlock[] {
  const added = add === undefined ? blocks : withBlockAdded(blocks, newBlock(add));
  return move === undefined ? added : withBlockMoved(added, move.from, move.to);
}

const blockView = (block: CardioBlock): SessionView['blocks'][number] => {
  const total = { total_seconds: secondsOfBlock(block) };
  if (block.type === 'step') return { ...block, ...total };
  const { restAfterLast, ...interval } = block;
  return { ...interval, rest_after_last: restAfterLast, ...total };
};

const partsOf = (blocks: readonly CardioBlock[]): SessionView['parts'] =>
  blocks.flatMap((block, index) =>
    segmentsOfBlocks([block]).map((segment) => {
      const { from, to } = zoneSpanOf(segment.cardio);
      const { kind } = segment.cardio;
      return { block: index, kind, seconds: segmentSeconds(segment), zone_from: from, zone_to: to };
    }),
  );

export function sessionFor(request: SessionRequest): SessionView {
  const source = sourceOf(request);
  const blocks = changed(source.blocks, request);
  const segments = segmentsOfBlocks(blocks);
  const parts = partsOf(blocks);
  return {
    template: source.template,
    type: source.type ?? builtSessionType(source.template, blocks),
    modality: source.modality ?? null,
    blocks: blocks.map(blockView),
    parts,
    sets: setsOfSegments(segments),
    segments: plannedSegmentsOf(segments),
    seconds: parts.reduce((sum, part) => sum + part.seconds, 0),
    meters: metersOfSegments(segments),
    can_run: canRunBlocks(blocks),
  };
}
