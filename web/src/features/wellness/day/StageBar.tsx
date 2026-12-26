import { formatTime } from '../../../lib/format';
import {
  STAGE_COLORS,
  STAGE_NAMES,
  stageBlocks,
  stageMinutes,
  type Night,
  type StageBlock,
  type StageKind,
} from '../../../wellness/stages';
import { durationText } from '../../../wellness/words';

const LANES: readonly StageKind[] = ['awake', 'rem', 'light', 'deep'];

/** The stages over the night, a lane each, time running left to right. */
function Hypnogram({ night, blocks }: { night: Night; blocks: readonly StageBlock[] }) {
  const total = night.inBedMinutes ?? 1;
  const share = (minutes: number) => `${(100 * minutes) / total}%`;
  return (
    <div className="pb-2 pt-1" aria-hidden>
      {LANES.map((lane) => (
        <div key={lane} className="grid h-6 grid-cols-[3rem_minmax(0,1fr)] items-center">
          <span className="text-xs text-mu">{STAGE_NAMES[lane]}</span>
          <span className="relative h-full">
            <span className="absolute inset-x-0 top-1/2 border-t border-line" />
            {blocks
              .filter(({ kind }) => kind === lane)
              .map(({ from, minutes }) => (
                <span
                  key={from}
                  className="absolute inset-y-[5px] min-w-[2px] rounded-[3px]"
                  style={{
                    left: share(from),
                    width: share(minutes),
                    background: STAGE_COLORS[lane],
                  }}
                />
              ))}
          </span>
        </div>
      ))}
      {night.start && night.end && (
        <p className="flex justify-between pl-12 pt-1 text-xs tabular-nums text-mu">
          <span>{formatTime(night.start)}</span>
          <span>{formatTime(night.end)}</span>
        </p>
      )}
    </div>
  );
}

/** The stages of a measured night: over its hours when the phone kept them, and their minutes. */
export function StageBar({ night }: { night: Night | null | undefined }) {
  const stages = night ? stageMinutes(night) : [];
  if (!night || stages.length === 0) return null;
  const blocks = stageBlocks(night);
  return (
    <div className="pb-3 pt-1.5">
      {blocks.length > 0 && <Hypnogram night={night} blocks={blocks} />}
      <div className="flex h-2 gap-[2px] overflow-hidden rounded-full" aria-hidden>
        {stages.map(({ kind, minutes }) => (
          <span key={kind} style={{ flexGrow: minutes, background: STAGE_COLORS[kind] }} />
        ))}
      </div>
      <ul className="mt-2 flex flex-wrap gap-x-5 gap-y-1 text-[13px]">
        {stages.map(({ kind, minutes }) => (
          <li key={kind} className="flex items-center gap-1.5">
            <span className="h-2 w-2 rounded-[2px]" style={{ background: STAGE_COLORS[kind] }} />
            <span className="text-mu">{STAGE_NAMES[kind]}</span>
            <span className="tabular-nums">{durationText(minutes)}</span>
          </li>
        ))}
      </ul>
    </div>
  );
}
