import { ArrowLeft } from 'lucide-react';
import { lowerWeekName, weekName } from '../planUnit';
import { Menu } from '../../ui/Menu';
import { Status } from '../../ui/Status';
import { copyToEmpty, weekMenu } from '../acrossMenu';
import { slotAcrossWeeks, type WeekOfSlot } from '../acrossWeeks';
import { changeSlot } from '../slotPatches';
import type { SlotDocument } from '../model';
import { usesPercent } from '../percent';
import { weekKindOf } from '../program';
import { applyDayEdit, weekOf } from '../programResolve';
import { programTechniques } from '../techniques';
import { moveOverCells } from './gridKeys';
import { PrescriptionCells, PrescriptionHeads, RowText, useCellColumns } from './PrescriptionCells';
import { useDesk } from './useDesk';
import { t } from '../../text/text';

function WeekCell({ week }: { week: number }) {
  const { program, unit } = useDesk();
  const document = weekOf(program, week);
  const kind = weekKindOf(document);
  const label = document.label?.trim();
  return (
    <td className="max-w-0 py-2 pl-2 pr-3">
      <span className="block truncate font-medium" title={label}>
        {weekName(unit, week)}
        {label && label !== weekName(unit, week) && (
          <span className="font-normal text-mu"> · {label}</span>
        )}
      </span>
      {kind !== 'normal' && (
        <Status tone={kind === 'deload' ? 'warn' : 'bl'} className="text-xs">
          {kind === 'deload' ? t('Deload') : t('Intro')}
        </Status>
      )}
    </td>
  );
}

function WeekRowOfSlot({
  row,
  at,
  slotId,
  name,
  inPercent,
}: {
  row: WeekOfSlot;
  /** Its place among the rows that can be typed into. */
  at: number;
  slotId: string;
  name: string;
  /** Some week plans the exercise in percentages. */
  inPercent: boolean;
}) {
  const desk = useDesk();
  const { program, dayId, unit } = desk;
  return (
    <tr className="border-b border-line hover:bg-hover">
      <WeekCell week={row.week} />
      {row.slot ? (
        <PrescriptionCells
          slot={row.slot}
          row={at}
          about={t('{name} in {unit, select, Cycle{cycle} other{week}} {week}', {
            name,
            unit,
            week: row.week,
          })}
          techniques={programTechniques(program)}
          inPercent={inPercent}
          onChange={(change, what) =>
            desk.edit(
              applyDayEdit(program, dayId, [row.week], changeSlot(slotId, change)),
              t('change {what} of {name} in {unit, select, Cycle{cycle} other{week}} {week}', {
                what,
                name,
                unit,
                week: row.week,
              }),
            )
          }
        />
      ) : (
        <RowText inPercent={inPercent} className="text-mu">
          {t('Not in this {unit, select, Cycle{cycle} other{week}}', { unit })}
        </RowText>
      )}
      <td className="w-10 text-right">
        <Menu
          label={t('Actions for {name} in {unit, select, Cycle{cycle} other{week}} {week}', {
            name,
            unit,
            week: row.week,
          })}
          items={weekMenu(desk, slotId, name, row)}
          className="btn btn-ghost p-1"
        />
      </td>
    </tr>
  );
}

function CopyToEmpty({ slot, rows }: { slot: SlotDocument; rows: readonly WeekOfSlot[] }) {
  const desk = useDesk();
  const fill = copyToEmpty(desk, { slot, week: desk.week, name: desk.nameOf(slot) }, rows);
  if (fill === null) return null;
  return (
    <button type="button" className="btn btn-secondary" onClick={fill.run}>
      {fill.label}
    </button>
  );
}

/** One exercise through every week of the program, a row per week, each edited on its own. */
export function AcrossWeeks({ slot }: { slot: SlotDocument }) {
  const desk = useDesk();
  const { program, dayId, day, week, unit } = desk;
  const name = desk.nameOf(slot);
  const rows = slotAcrossWeeks(program, dayId, slot.id);
  const typed = rows.filter((row) => row.slot !== null);
  const inPercent = rows.some((row) => row.slot !== null && usesPercent(row.slot));
  const columns = useCellColumns(inPercent);
  return (
    <div className="px-5 pb-10 pt-4">
      <button
        type="button"
        className="link inline-flex items-center gap-1 text-[13px]"
        onClick={() => desk.setAcross(false)}
      >
        <ArrowLeft size={13} /> {day.name}, {lowerWeekName(unit, week)}
      </button>
      <div className="flex flex-wrap items-center gap-3 pb-3 pt-1">
        <div className="min-w-48 flex-1">
          <h2 className="text-[15px] font-semibold">
            {t('{name} across {unit, select, Cycle{cycles} other{weeks}}', { name, unit })}
          </h2>
          <p className="text-xs text-mu">
            {t('Each row changes its own {unit, select, Cycle{cycle} other{week}} only.', { unit })}
          </p>
        </div>
        <CopyToEmpty slot={slot} rows={rows} />
      </div>
      <div className="@container">
        <table
          className="w-full table-fixed border-collapse text-[13.5px] tabular-nums"
          aria-label={t('{name} across {unit, select, Cycle{cycles} other{weeks}}', { name, unit })}
          onKeyDown={(event) => moveOverCells(event, { rows: typed.length, columns })}
        >
          <thead>
            <tr className="border-b border-line">
              <th scope="col" className="desk-th pl-2">
                {t('{unit, select, Cycle{Cycle} other{Week}}', { unit })}
              </th>
              <PrescriptionHeads inPercent={inPercent} />
              <th className="w-10" aria-label={t('Actions')} />
            </tr>
          </thead>
          <tbody>
            {rows.map((row) => (
              <WeekRowOfSlot
                key={row.week}
                row={row}
                at={typed.indexOf(row)}
                slotId={slot.id}
                name={name}
                inPercent={inPercent}
              />
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
