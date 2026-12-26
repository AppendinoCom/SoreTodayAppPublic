import { useMemo, type ReactNode } from 'react';
import { effortName, type EffortShown } from '../../prefs/effort';
import { useEffortShown } from '../../prefs/EffortShown';
import { cn } from '../../ui/cn';
import { TextCell } from '../../ui/TextCell';
import {
  intensityText,
  parsePercents,
  parseRests,
  parseRir,
  parseWarmups,
  parseWorking,
  percentsText,
  restsText,
  rirText,
  workingText,
} from '../cells';
import type { SlotDocument } from '../model';
import { takesPercent } from '../percent';
import { useSlotLoad } from '../PercentLoads';
import { slotSetCounts } from '../sets';
import type { SlotChange } from '../slotPatches';
import type { Technique } from '../techniques';
import { cellName } from './gridKeys';
import { inSentence, t } from '../../text/text';

interface CellSpec {
  label: string;
  /** What Undo calls a change of it, where the label does not read in a sentence. */
  what?: string;
  className: string;
  textOf: (slot: SlotDocument) => string;
  parse: (text: string) => SlotChange | null;
  /** What the value comes to, under it. */
  Note?: (props: { slot: SlotDocument }) => ReactNode;
  /** Whether an exercise can have a value here at all. */
  fits?: (slot: SlotDocument) => boolean;
}

const WARMUPS: CellSpec = {
  label: t('Warm-up sets'),
  className: 'w-[68px]',
  textOf: (slot) => String(slotSetCounts(slot).warmups || ''),
  parse: parseWarmups,
};
const WORKING: CellSpec = {
  label: t('Working sets'),
  className: 'w-[100px]',
  textOf: workingText,
  parse: parseWorking,
};
const PERCENTS: CellSpec = {
  label: t('% of 1RM'),
  what: t('the percentages'),
  className: 'w-[84px]',
  textOf: percentsText,
  parse: parsePercents,
  Note: PercentWeight,
  fits: takesPercent,
};
const RESTS: CellSpec = {
  label: t('Rest'),
  className: 'w-14',
  textOf: restsText,
  parse: parseRests,
};

/** What the percentages of the working sets come to. */
function PercentWeight({ slot }: { slot: SlotDocument }) {
  const { weight } = useSlotLoad(slot);
  return (
    weight && (
      <span className="-mr-1.5 block truncate pl-1.5 text-xs text-mu" title={weight}>
        {weight}
      </span>
    )
  );
}

/**
 * The cells to type into: one for percentages only where some are planned, one for effort on the
 * lifter's scale, none where it is not tracked.
 */
function cellsFor(effort: EffortShown, inPercent: boolean): CellSpec[] {
  const load = inPercent ? [PERCENTS] : [];
  if (effort === null) return [WARMUPS, WORKING, ...load, RESTS];
  const aim: CellSpec = {
    label: effortName(effort),
    className: 'w-14',
    textOf: (slot) => rirText(slot, effort),
    parse: (text) => parseRir(text, effort),
  };
  return [WARMUPS, WORKING, ...load, aim, RESTS];
}

function useCells(inPercent: boolean): CellSpec[] {
  const effort = useEffortShown();
  return useMemo(() => cellsFor(effort, inPercent), [effort, inPercent]);
}

/** How many cells of a row can be typed into. */
export const useCellColumns = (inPercent: boolean): number => useCells(inPercent).length;

/** In a narrow table the names come first; with one more column the others give way sooner. */
const warmupsShow = (inPercent: boolean): string =>
  inPercent ? '@max-[600px]:hidden' : '@max-[480px]:hidden';
const intensityShows = (inPercent: boolean): string =>
  inPercent ? '@max-[690px]:hidden' : '@max-[600px]:hidden';

/** The headings over `PrescriptionCells`. */
export function PrescriptionHeads({ inPercent }: { inPercent: boolean }) {
  const effort = useEffortShown();
  return (
    <>
      <th scope="col" className={`desk-th w-[68px] ${warmupsShow(inPercent)}`}>
        {t('Warm-up')}
      </th>
      <th scope="col" className="desk-th w-[100px]">
        {t('Working')}
      </th>
      {inPercent && (
        <th scope="col" className="desk-th w-[84px]">
          {t('% of 1RM')}
        </th>
      )}
      {effort && (
        <th scope="col" className="desk-th w-14">
          {effortName(effort)}
        </th>
      )}
      <th scope="col" className="desk-th w-14">
        {t('Rest')}
      </th>
      <th scope="col" className={`desk-th w-32 ${intensityShows(inPercent)}`}>
        {t('Intensity')}
      </th>
    </>
  );
}

/** What the last sets of an exercise are: its named technique, else the kinds of sets. */
export function intensityOf(slot: SlotDocument, techniques: readonly Technique[]): string {
  const named = techniques.find((technique) => technique.id === slot.technique)?.name;
  return named ?? intensityText(slot);
}

/**
 * One text in place of a row's cells. The columns that give way in a narrow table keep cells of
 * their own, so the text never spans one that is not there.
 */
export function RowText({
  inPercent,
  className,
  children,
}: {
  inPercent: boolean;
  className?: string;
  children: string;
}) {
  const columns = useCellColumns(inPercent);
  return (
    <>
      <td className={`w-[68px] ${warmupsShow(inPercent)}`} />
      <td
        colSpan={columns - 1}
        className={cn('max-w-0 truncate px-1.5', className)}
        title={children}
      >
        {children}
      </td>
      <td className={`w-32 ${intensityShows(inPercent)}`} />
    </>
  );
}

/** The cells of one exercise in one row, edited in place: warm-ups, sets, effort and rest. */
export function PrescriptionCells({
  slot,
  row,
  about,
  techniques,
  inPercent,
  onChange,
}: {
  slot: SlotDocument;
  row: number;
  /** Whose cells these are, for a screen reader. */
  about: string;
  techniques: readonly Technique[];
  /** The table has a column for percentages. */
  inPercent: boolean;
  onChange: (change: SlotChange, what: string) => void;
}) {
  const cells = useCells(inPercent);
  // A cardio exercise has a session in place of sets; it is built in the inspector.
  if (slot.input === 'distance')
    return <RowText inPercent={inPercent}>{workingText(slot) || '–'}</RowText>;
  return (
    <>
      {cells.map((cell, column) => (
        <td
          key={cell.label}
          className={`${cell.className} pr-1.5 align-middle ${column === 0 ? warmupsShow(inPercent) : ''}`}
        >
          <TextCell
            value={cell.textOf(slot)}
            label={t('{label} of {about}', { label: cell.label, about })}
            placeholder="–"
            data-cell={cellName({ row, column })}
            readOnly={cell.fits?.(slot) === false}
            isValid={(text) => cell.parse(text) !== null}
            onCommit={(text) => {
              const change = cell.parse(text);
              if (change) onChange(change, cell.what ?? inSentence(cell.label));
            }}
          />
          {cell.Note && <cell.Note slot={slot} />}
        </td>
      ))}
      <td className={`w-32 truncate pr-2 text-mu ${intensityShows(inPercent)}`}>
        {intensityOf(slot, techniques) || '–'}
      </td>
    </>
  );
}
