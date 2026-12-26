import { cn } from '../ui/cn';
import { PART_COLOR } from './labels';
import type { PartKind } from './types';
import { t, tc } from '../text/text';

/** A line of a session: a kind of part of one of its blocks. */
export interface PartsRow {
  key: string;
  kind: PartKind;
  label: string;
  /** What to keep to: `Zone 2 · 133–145 bpm`. */
  target: string;
  /** `10:00`, `6 × 400 m`. */
  amount: string;
}

const cell = 'py-2.5 align-baseline';
const head = 'py-1.5 font-normal';

function PartLine({ row }: { row: PartsRow }) {
  return (
    <tr className="border-b border-line last:border-b-0">
      <td className={cn(cell, 'pr-4')}>
        <span className="flex items-center gap-2.5">
          <span className={cn('h-2.5 w-2.5 shrink-0 rounded-[2px]', PART_COLOR[row.kind])} />
          <span className="font-medium">{row.label}</span>
        </span>
        <span className="mt-0.5 block pl-5 text-xs text-mu lg:hidden">{row.target}</span>
      </td>
      <td className={cn(cell, 'hidden pr-4 text-mu lg:table-cell')}>{row.target}</td>
      <td className={cn(cell, 'whitespace-nowrap text-right tabular-nums')}>{row.amount}</td>
    </tr>
  );
}

/** What a session asks for, a line for each kind of part of its blocks. */
export function PartsTable({ rows }: { rows: readonly PartsRow[] }) {
  return (
    <table className="w-full border-collapse text-sm">
      <thead>
        <tr className="border-b border-line text-th text-mu">
          <th scope="col" className={cn(head, 'text-left')}>
            {t('Part')}
          </th>
          <th scope="col" className={cn(head, 'hidden text-left lg:table-cell')}>
            {t('Target')}
          </th>
          <th scope="col" className={cn(head, 'text-right')}>
            {tc('time', 'Length')}
          </th>
        </tr>
      </thead>
      <tbody>
        {rows.map((row) => (
          <PartLine key={row.key} row={row} />
        ))}
      </tbody>
    </table>
  );
}
